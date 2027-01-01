import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../data/database.dart';
import 'online_api.dart';
import 'online_repo.dart';

/// Online saving is for the web version. The Android app has no internet
/// permission and keeps its records on the phone.
final canSaveOnlineProvider = Provider<bool>((ref) => kIsWeb);

final onlineRepoProvider = Provider<OnlineRepo>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  // The server that gave this page also keeps the records.
  return OnlineRepo(
    ref.watch(databaseProvider),
    OnlineApi(client, Uri.base.resolve('/')),
  );
});

/// The account of this browser; null when there is none.
final onlineAccountProvider = StreamProvider<OnlineRow?>(
  (ref) => ref.watch(canSaveOnlineProvider)
      ? ref.watch(onlineRepoProvider).watch()
      : Stream.value(null),
);

/// How saving is going.
sealed class SaveState {
  const SaveState();
}

/// No account here, or nothing has been tried yet.
class SaveIdle extends SaveState {
  const SaveIdle();
}

class Saving extends SaveState {
  const Saving();
}

class Saved extends SaveState {
  const Saved();
}

class SaveChoice extends SaveState {
  const SaveChoice(this.choice);
  final NeedsChoice choice;
}

class SaveFailed extends SaveState {
  const SaveFailed(this.problem);
  final OnlineProblem problem;
}

/// Wait this long after the last change, so one pack up is one save.
const saveAfter = Duration(seconds: 3);

/// Without internet, try again this often.
const retryAfter = Duration(seconds: 30);

/// Saves by itself: when the app opens, comes back, or a record changes.
class OnlineSaver extends Notifier<SaveState> {
  Timer? _timer;
  Future<void>? _running;
  bool _again = false;

  @override
  SaveState build() {
    if (!ref.watch(canSaveOnlineProvider)) return const SaveIdle();
    final changes = ref
        .watch(onlineRepoProvider)
        .recordChanges
        .listen((_) => _soon(saveAfter));
    final life = AppLifecycleListener(onResume: saveNow, onHide: saveNow);
    ref.onDispose(() {
      _timer?.cancel();
      changes.cancel();
      life.dispose();
    });
    _soon(Duration.zero);
    return const SaveIdle();
  }

  void _soon(Duration wait) {
    _timer?.cancel();
    _timer = Timer(wait, saveNow);
  }

  /// Saves now. A call while one is running makes it look once more after.
  Future<void> saveNow() {
    _timer?.cancel();
    _again = true;
    return _running ??= _run().whenComplete(() => _running = null);
  }

  Future<void> _run() async {
    while (_again) {
      _again = false;
      await _during((repo) async {
        final a = await repo.account();
        if (a == null) return const SaveIdle();
        if (a.token.isEmpty) return const SaveFailed(OnlineProblem.signedOut);
        return switch (await repo.sync()) {
          final NeedsChoice c => SaveChoice(c),
          InStep() => const Saved(),
        };
      });
    }
  }

  Future<void> _during(Future<SaveState> Function(OnlineRepo) job) async {
    final repo = ref.read(onlineRepoProvider);
    if (state is! SaveChoice && state is! SaveIdle) state = const Saving();
    try {
      state = await job(repo);
    } on OnlineException catch (e) {
      state = SaveFailed(e.problem);
      if (e.problem == OnlineProblem.offline ||
          e.problem == OnlineProblem.changed) {
        _soon(retryAfter);
      }
    } catch (e) {
      debugPrint('Online save failed: $e');
      state = const SaveFailed(OnlineProblem.offline);
      _soon(retryAfter);
    }
  }

  /// Runs something the seller asked for (sign out, go back to an older
  /// save) while no save is running, then looks again. Throws what it throws.
  Future<T> alone<T>(Future<T> Function(OnlineRepo repo) job) async {
    while (_running != null) {
      await _running;
    }
    final done = Completer<void>();
    _running = done.future;
    try {
      return await job(ref.read(onlineRepoProvider));
    } finally {
      _running = null;
      done.complete();
      unawaited(saveNow());
    }
  }
}

final onlineSaverProvider = NotifierProvider<OnlineSaver, SaveState>(
  OnlineSaver.new,
);
