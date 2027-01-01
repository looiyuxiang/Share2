import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/strings.dart';
import '../../data/backup.dart';
import '../../online/online_api.dart';
import '../../online/online_repo.dart';
import '../../online/online_saver.dart';
import '../common/fields.dart';
import 'sign_in_form.dart';

String whenLabel(DateTime t) => '${dayLabel(t, year: true)}, ${timeLabel(t)}';

String _holds(BackupInfo i) =>
    S.copyHas(i.stallNights, i.transactions, i.bills);

/// Yes or no, before something that replaces or deletes records.
Future<bool> askFirst(
  BuildContext context,
  String question,
  String yes, {
  bool danger = false,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        content: Text(question),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(S.cancel),
          ),
          TextButton(
            style: danger
                ? TextButton.styleFrom(
                    foregroundColor: Theme.of(c).colorScheme.error,
                  )
                : null,
            onPressed: () => Navigator.pop(c, true),
            child: Text(yes),
          ),
        ],
      ),
    ) ??
    false;

/// Me → Save online (web version): make an account or sign in, then see that
/// saving works.
class OnlineScreen extends ConsumerStatefulWidget {
  const OnlineScreen({super.key});

  @override
  ConsumerState<OnlineScreen> createState() => _OnlineScreenState();
}

class _OnlineScreenState extends ConsumerState<OnlineScreen> {
  /// Which form is open; null = the first page.
  SignInKind? _form;

  /// A new recovery code, until the seller says it is written down.
  String? _code;
  bool _busy = false;

  void _say(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _run(
    Future<void> Function(OnlineRepo repo) job, {
    String? done,
    String Function(OnlineProblem)? words,
  }) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ref.read(onlineSaverProvider.notifier).alone(job);
      if (done != null) _say(done);
    } on OnlineException catch (e) {
      _say((words ?? onlineProblemText)(e.problem));
    } catch (_) {
      _say(S.somethingWrong);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signOut() async {
    if (!await askFirst(context, S.signOutAsk, S.signOut)) return;
    await _run(
      (r) => r.signOut(),
      words: (p) => switch (p) {
        OnlineProblem.offline ||
        OnlineProblem.changed ||
        OnlineProblem.tooBig => S.signOutNotSaved,
        _ => onlineProblemText(p),
      },
    );
  }

  Future<void> _deleteAccount() async {
    if (!await askFirst(
      context,
      S.deleteAccountAsk,
      S.deleteAccount,
      danger: true,
    )) {
      return;
    }
    await _run((r) => r.deleteAccount(), done: S.accountDeleted);
  }

  Future<void> _otherAccount(String name) async {
    if (!await askFirst(
      context,
      S.notMyAccountAsk(name),
      S.removeHere,
      danger: true,
    )) {
      return;
    }
    await _run((r) => r.forgetHere());
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(onlineAccountProvider);
    final account = async.value;
    final code = _code;
    final form = _form;
    final signedIn = account != null && account.token.isNotEmpty;
    final List<Widget> page;
    if (code != null) {
      page = _codePage(context, code);
    } else if (!async.hasValue) {
      page = const [];
    } else if (signedIn) {
      page = _signedIn(context, account.name, account.savedAt);
    } else if (account != null) {
      // The session ended. The records here are this account's.
      page = [
        Working(S.signedOutOnline),
        const SizedBox(height: 16),
        _formOf(
          form == SignInKind.recover ? SignInKind.recover : SignInKind.signIn,
          fixedName: account.name,
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: _busy ? null : () => _otherAccount(account.name),
          child: Text(S.notMyAccount),
        ),
      ];
    } else if (form != null) {
      page = [_formOf(form)];
    } else {
      page = [
        Working(S.onlineWhy),
        const SizedBox(height: 20),
        MainButton(
          label: S.makeAccount,
          icon: Icons.cloud_upload_outlined,
          onPressed: () => setState(() => _form = SignInKind.signUp),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
          ),
          onPressed: () => setState(() => _form = SignInKind.signIn),
          child: Text(S.haveAccount),
        ),
      ];
    }
    // Back from a form goes to the page before it, not out of the screen.
    final inside = form != null && code == null && !signedIn;
    return PopScope(
      canPop: !inside && code == null,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && inside) {
          setState(
            () => _form = form == SignInKind.recover ? SignInKind.signIn : null,
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(S.onlineTitle)),
        body: SafeArea(
          child: ListView(
            key: ValueKey((form, code, signedIn)),
            padding: const EdgeInsets.all(20),
            children: page,
          ),
        ),
      ),
    );
  }

  Widget _formOf(SignInKind kind, {String? fixedName}) => SignInForm(
    key: ValueKey(kind),
    kind: kind,
    fixedName: fixedName,
    onForgot: () => setState(() => _form = SignInKind.recover),
    onDone: (code) => setState(() {
      _code = code;
      _form = null;
    }),
  );

  List<Widget> _codePage(BuildContext context, String code) {
    final text = Theme.of(context).textTheme;
    return [
      Semantics(
        header: true,
        child: Text(S.writeCodeDown, style: text.headlineSmall),
      ),
      const SizedBox(height: 8),
      Text(S.writeCodeWhy, style: text.bodyLarge),
      const SizedBox(height: 20),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SelectableText(
            code,
            textAlign: TextAlign.center,
            style: text.headlineSmall,
          ),
        ),
      ),
      const SizedBox(height: 8),
      TextButton.icon(
        onPressed: () async {
          await Clipboard.setData(ClipboardData(text: code));
          _say(S.codeCopied);
        },
        icon: const Icon(Icons.copy),
        label: Text(S.copyCode),
      ),
      const SizedBox(height: 12),
      MainButton(
        label: S.codeWritten,
        onPressed: () => setState(() => _code = null),
      ),
    ];
  }

  List<Widget> _signedIn(BuildContext context, String name, DateTime? savedAt) {
    final text = Theme.of(context).textTheme;
    final error = Theme.of(context).colorScheme.error;
    final state = ref.watch(onlineSaverProvider);
    return [
      if (state case SaveChoice(:final choice))
        ..._choice(context, choice)
      else
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(switch (state) {
                      Saved() => Icons.cloud_done_outlined,
                      SaveFailed() => Icons.cloud_off_outlined,
                      _ => Icons.cloud_upload_outlined,
                    }, size: 32),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Semantics(
                        liveRegion: true,
                        child: Text(switch (state) {
                          Saved() => S.savedOnline,
                          SaveFailed() => S.notSavedYet,
                          _ => S.savingOnline,
                        }, style: text.titleLarge),
                      ),
                    ),
                  ],
                ),
                if (savedAt != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    S.savedOnlineAt(whenLabel(savedAt)),
                    style: text.bodyLarge,
                  ),
                ],
                if (state case SaveFailed(:final problem)) ...[
                  const SizedBox(height: 8),
                  Text(
                    problem == OnlineProblem.offline
                        ? S.noInternet
                        : onlineProblemText(problem),
                    style: text.bodyLarge,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: ref.read(onlineSaverProvider.notifier).saveNow,
                    child: Text(S.tryAgain),
                  ),
                ],
              ],
            ),
          ),
        ),
      const SizedBox(height: 12),
      if (state is! SaveChoice)
        Card(
          clipBehavior: Clip.antiAlias,
          child: ExpansionTile(
            leading: const Icon(Icons.history),
            title: Text(S.olderSaves),
            children: [_OlderSaves(busy: _busy, onPick: _goBack)],
          ),
        ),
      Card(
        child: ListTile(
          leading: const Icon(Icons.logout),
          title: Text(S.signOut),
          subtitle: Text(S.signedInAs(name)),
          enabled: !_busy,
          onTap: _signOut,
        ),
      ),
      Card(
        clipBehavior: Clip.antiAlias,
        child: ExpansionTile(
          leading: Icon(Icons.delete_forever_outlined, color: error),
          title: Text(S.deleteAccount),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(S.deleteAccountWhy, style: text.bodyLarge),
            const SizedBox(height: 12),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: error,
                side: BorderSide(color: error),
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: _busy ? null : _deleteAccount,
              child: Text(S.deleteAccount),
            ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _choice(BuildContext context, NeedsChoice c) {
    final text = Theme.of(context).textTheme;
    Widget copy(IconData icon, String title, String holds, VoidCallback use) =>
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(icon),
                    const SizedBox(width: 12),
                    Expanded(child: Text(title, style: text.titleLarge)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(holds, style: text.bodyLarge),
                const SizedBox(height: 12),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: _busy ? null : use,
                  child: Text(S.useThis),
                ),
              ],
            ),
          ),
        );
    final online = c.online;
    return [
      Semantics(
        header: true,
        child: Text(S.chooseTitle, style: text.headlineSmall),
      ),
      const SizedBox(height: 8),
      Text(S.chooseWhy, style: text.bodyLarge),
      const SizedBox(height: 16),
      copy(
        Icons.devices,
        S.copyHere,
        _holds(c.here),
        () => _run((r) => r.keepHere(), done: S.savedOnline),
      ),
      copy(
        Icons.cloud_outlined,
        S.copyOnline,
        online == null
            ? S.copyEmpty
            : '${S.copyFrom(whenLabel(online.made))}\n${_holds(online)}',
        () => _run((r) => r.keepOnline(), done: S.savedOnline),
      ),
    ];
  }

  Future<void> _goBack(({int revision, DateTime savedAt}) old) async {
    ({String backup, BackupInfo info})? found;
    await _run((r) async => found = await r.readOlder(old.revision));
    final f = found;
    if (f == null || !mounted) return;
    if (!await askFirst(
      context,
      S.goBackAsk(whenLabel(old.savedAt), _holds(f.info)),
      S.goBack,
    )) {
      return;
    }
    await _run((r) => r.goBackTo(f.backup), done: S.wentBack);
  }
}

/// The older saves, asked for when opened and again after each save.
class _OlderSaves extends ConsumerStatefulWidget {
  const _OlderSaves({required this.busy, required this.onPick});
  final bool busy;
  final void Function(({int revision, DateTime savedAt})) onPick;

  @override
  ConsumerState<_OlderSaves> createState() => _OlderSavesState();
}

class _OlderSavesState extends ConsumerState<_OlderSaves> {
  late Future<List<({int revision, DateTime savedAt})>> _list = _load();

  void _again() => setState(() {
    _list = _load();
  });

  Future<List<({int revision, DateTime savedAt})>> _load() =>
      // Shown by the builder below; ignored if the screen is gone by then.
      ref.read(onlineRepoProvider).older()..ignore();

  @override
  Widget build(BuildContext context) {
    ref.listen(onlineAccountProvider.select((a) => a.value?.revision), (
      _,
      now,
    ) {
      if (now != null) _again(); // null: just signed out.
    });
    return FutureBuilder(
      future: _list,
      builder: (context, snap) {
        final list = snap.data;
        if (snap.hasError) {
          return ListTile(
            title: Text(S.noConnection),
            trailing: const Icon(Icons.refresh),
            onTap: _again,
          );
        }
        if (list == null) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: LinearProgressIndicator(),
          );
        }
        if (list.isEmpty) return ListTile(title: Text(S.noOlderSaves));
        return Column(
          children: [
            for (final s in list)
              ListTile(
                title: Text(whenLabel(s.savedAt)),
                trailing: const Icon(Icons.chevron_right),
                enabled: !widget.busy,
                onTap: () => widget.onPick(s),
              ),
          ],
        );
      },
    );
  }
}
