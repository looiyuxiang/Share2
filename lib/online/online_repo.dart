import 'dart:math';

import 'package:drift/drift.dart';

import '../data/backup.dart';
import '../data/database.dart';
import 'online_api.dart';
import 'stretch.dart';

/// 012-345 6789 and 0123456789 are the same name.
String tidyName(String s) =>
    s.toLowerCase().replaceAll(RegExp(r'[\s\-\u2010-\u2015]'), '');

bool validName(String s) => tidyName(s).length >= 3 && tidyName(s).length <= 60;

const minPassword = 8;

/// 16 letters and numbers, without the ones that look alike (0 O, 1 I L).
String newRecoveryCode(Random random) {
  const letters = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  final c = [for (var i = 0; i < 16; i++) letters[random.nextInt(31)]].join();
  return [for (var i = 0; i < 16; i += 4) c.substring(i, i + 4)].join('-');
}

bool validCode(String s) => _tidyCode(s).length == 16;

String _tidyCode(String s) =>
    s.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');

/// How the records here and online compare after [OnlineRepo.sync].
sealed class SyncResult {
  const SyncResult();
}

/// The same in both places.
class InStep extends SyncResult {
  const InStep();
}

/// Both changed since they last matched. Nothing was overwritten: the seller
/// picks with [OnlineRepo.keepHere] or [OnlineRepo.keepOnline].
class NeedsChoice extends SyncResult {
  const NeedsChoice({required this.here, required this.online});
  final BackupInfo here;

  /// Null when the online copy was deleted.
  final BackupInfo? online;
}

/// Keeps this browser's records and the seller's online copy the same.
///
/// The browser's own database stays the one the app works on, so everything
/// works without internet. The online copy is the whole backup file with a
/// revision number. A save only goes through on top of the revision this
/// browser last matched, so one device can't wipe out another's night unseen.
class OnlineRepo {
  OnlineRepo(
    this.db,
    this.api, {
    DateTime Function()? clock,
    Random? random,
    Future<String> Function(String password, String name)? stretcher,
  }) : _clock = clock ?? DateTime.now,
       _random = random ?? Random.secure(),
       _stretch = stretcher ?? stretch;
  final AppDatabase db;
  final OnlineApi api;
  final DateTime Function() _clock;
  final Random _random;
  final Future<String> Function(String password, String name) _stretch;

  Future<OnlineRow?> account() => (db.select(
    db.onlineAccounts,
  )..where((a) => a.id.equals(1))).getSingleOrNull();

  Stream<OnlineRow?> watch() async* {
    yield await account();
    await for (final _ in db.tableUpdates(
      TableUpdateQuery.onTable(db.onlineAccounts),
    )) {
      yield await account();
    }
  }

  /// Any record changed.
  Stream<void> get recordChanges => db.tableUpdates(
    TableUpdateQuery.onAllTables([
      for (final t in db.allTables)
        if (!notBackedUp.contains(t.actualTableName)) t,
    ]),
  );

  Future<void> _update(OnlineAccountsCompanion c) =>
      (db.update(db.onlineAccounts)..where((a) => a.id.equals(1))).write(c);

  // ---- Signing in

  /// Makes an account. Returns the recovery code, to show once.
  Future<String> signUp(String name, String password) async {
    final n = tidyName(name);
    final code = newRecoveryCode(_random);
    await _signedIn(
      n,
      await api.signUp(n, await _stretch(password, n), _tidyCode(code)),
    );
    return code;
  }

  Future<void> signIn(String name, String password) async {
    final n = tidyName(name);
    await _signedIn(n, await api.signIn(n, await _stretch(password, n)));
  }

  /// A new password with the recovery code. Returns the next code.
  Future<String> recover(String name, String code, String password) async {
    final n = tidyName(name);
    final next = newRecoveryCode(_random);
    await _signedIn(
      n,
      await api.recover(
        n,
        _tidyCode(code),
        await _stretch(password, n),
        _tidyCode(next),
      ),
    );
    return next;
  }

  Future<void> _signedIn(String name, String token) => db.transaction(() async {
    final before = await account();
    // The records here are another account's: never mix the two. The screen
    // only offers the same name, or to clear this browser first.
    if (before != null && before.name != name) {
      throw StateError('This browser holds another account');
    }
    if (before != null) {
      // Signed in again: what this browser last matched still holds.
      await _update(OnlineAccountsCompanion(token: Value(token)));
      return;
    }
    await db
        .into(db.onlineAccounts)
        .insert(
          OnlineAccountsCompanion.insert(
            id: const Value(1),
            name: name,
            token: token,
          ),
        );
  });

  // ---- Saving

  /// Runs [job]; a session that has ended is remembered, so the app can ask
  /// the seller to sign in again.
  Future<T> _asking<T>(String token, Future<T> Function() job) async {
    try {
      return await job();
    } on OnlineException catch (e) {
      if (e.problem == OnlineProblem.signedOut) {
        await (db.update(db.onlineAccounts)
              ..where((a) => a.token.equals(token)))
            .write(const OnlineAccountsCompanion(token: Value('')));
      }
      rethrow;
    }
  }

  Future<OnlineRow> _mustBeSignedIn() async {
    final a = await account();
    if (a == null || a.token.isEmpty) {
      throw const OnlineException(OnlineProblem.signedOut);
    }
    return a;
  }

  Future<({String text, String hash})> _here() async {
    // In a transaction, so it is never half of a change.
    final text = await db.transaction(() => makeBackup(db, _clock()));
    return (text: text, hash: recordsHash(db, text));
  }

  /// Makes the two places the same, when it is clear which is newer.
  Future<SyncResult> sync() async {
    for (var tries = 0; ; tries++) {
      try {
        return await _syncOnce();
      } on OnlineException catch (e) {
        // Another device (or tab) saved in between: look again.
        if (e.problem != OnlineProblem.changed || tries >= 4) rethrow;
      }
    }
  }

  Future<SyncResult> _syncOnce() async {
    final a = await _mustBeSignedIn();
    return _asking(a.token, () async {
      final head = await api.head(a.token);
      final here = await _here();
      // Already the same. Also when the last save arrived but its answer
      // never came back.
      if (here.hash == head.hash) {
        await _match(head.revision, here.hash, head.savedAt);
        return const InStep();
      }
      final mine =
          head.revision == a.revision ||
          (a.revision == 0 && head.hash.isEmpty) ||
          (head.hash.isNotEmpty && head.hash == a.sendingHash);
      if (mine) {
        await _push(
          a.token,
          here,
          base: head.revision,
          // Everything is gone here: maybe a mistake.
          keepPrevious: here.hash.isEmpty,
        );
        return const InStep();
      }
      if (here.hash.isEmpty || here.hash == a.savedHash) {
        final there = await api.load(a.token);
        await _replace(there.backup, there.head, ifStill: here.hash);
        return const InStep();
      }
      final there = await api.load(a.token);
      return NeedsChoice(
        here: readBackupInfo(db, here.text),
        online: there.backup == null ? null : _info(there.backup!),
      );
    });
  }

  Future<void> _match(int revision, String hash, DateTime? at) async {
    final a = await account();
    if (a == null || (a.revision == revision && a.savedHash == hash)) return;
    await _update(
      OnlineAccountsCompanion(
        revision: Value(revision),
        savedHash: Value(hash),
        sendingHash: const Value(''),
        savedAt: Value(at),
      ),
    );
  }

  Future<int> _push(
    String token,
    ({String text, String hash}) what, {
    required int base,
    bool keepPrevious = false,
  }) async {
    if (what.hash.isEmpty && base == 0) return 0; // Nothing to save yet.
    await _update(OnlineAccountsCompanion(sendingHash: Value(what.hash)));
    final done = await api.save(
      token,
      what.text,
      base: base,
      hash: what.hash,
      keepPrevious: keepPrevious,
    );
    await _match(done.revision, what.hash, done.savedAt);
    return done.revision;
  }

  /// Puts [backup] in place of the records here (null = no records), unless
  /// they changed since [ifStill] was worked out; then sync looks again.
  Future<void> _replace(
    String? backup,
    OnlineHead head, {
    required String ifStill,
  }) => db.transaction(() async {
    if ((await _here()).hash != ifStill) {
      throw const OnlineException(OnlineProblem.changed);
    }
    if (backup == null) {
      await deleteAllRecords(db);
    } else {
      await _restore(backup);
    }
    await _match(head.revision, (await _here()).hash, head.savedAt);
  });

  Future<void> _restore(String backup) async {
    try {
      await restoreBackup(db, backup);
    } on BackupException catch (e) {
      throw _asOnline(e);
    }
  }

  BackupInfo _info(String backup) {
    try {
      return readBackupInfo(db, backup);
    } on BackupException catch (e) {
      throw _asOnline(e);
    }
  }

  static OnlineException _asOnline(BackupException e) => OnlineException(
    e.problem == BackupProblem.tooNew
        ? OnlineProblem.tooNew
        : OnlineProblem.damaged,
  );

  // ---- Choosing between two copies. The other one stays in the older saves.

  Future<void> keepHere() async {
    final a = await _mustBeSignedIn();
    await _asking(a.token, () async {
      final head = await api.head(a.token);
      await _push(
        a.token,
        await _here(),
        base: head.revision,
        keepPrevious: true,
      );
    });
  }

  Future<void> keepOnline() async {
    final a = await _mustBeSignedIn();
    await _asking(a.token, () async {
      final there = await api.load(a.token);
      final here = await _here();
      if (there.backup != null) _info(there.backup!); // Readable?
      // This browser's records first, so they can be found again.
      final mine = await api.save(
        a.token,
        here.text,
        base: there.head.revision,
        hash: here.hash,
        keepPrevious: true,
      );
      await _match(mine.revision, here.hash, mine.savedAt);
      await _replace(there.backup, (
        revision: mine.revision,
        hash: here.hash,
        savedAt: mine.savedAt,
      ), ifStill: here.hash);
      // _replace marked them as matching; they don't until this is saved.
      await _push(
        a.token,
        await _here(),
        base: mine.revision,
        keepPrevious: true,
      );
    });
  }

  Future<List<({int revision, DateTime savedAt})>> older() async {
    final a = await _mustBeSignedIn();
    return _asking(a.token, () => api.older(a.token));
  }

  /// What the older save [revision] holds, to show before going back to it.
  Future<({String backup, BackupInfo info})> readOlder(int revision) async {
    final a = await _mustBeSignedIn();
    return _asking(a.token, () async {
      final text = await api.loadOlder(a.token, revision);
      return (backup: text, info: _info(text));
    });
  }

  /// Goes back to an older save. What was there before is kept as an older
  /// save too.
  Future<void> goBackTo(String backup) async {
    if (await sync() is NeedsChoice) {
      throw const OnlineException(OnlineProblem.changed);
    }
    final a = await _mustBeSignedIn();
    await _restore(backup);
    await _asking(
      a.token,
      () async =>
          _push(a.token, await _here(), base: a.revision, keepPrevious: true),
    );
  }

  // ---- Leaving

  /// Saves, signs out, and takes the records out of this browser, so the next
  /// person to use it doesn't see them. Throws and changes nothing when they
  /// can't be saved first.
  Future<void> signOut() async {
    if (await sync() is NeedsChoice) {
      throw const OnlineException(OnlineProblem.changed);
    }
    final a = await _mustBeSignedIn();
    await db.transaction(() async {
      if ((await _here()).hash != a.savedHash) {
        throw const OnlineException(OnlineProblem.changed);
      }
      await deleteAllRecords(db);
      await db.delete(db.onlineAccounts).go();
    });
    try {
      await api.signOut(a.token);
    } on OnlineException {
      // Signed out here all the same; the session ends by itself.
    }
  }

  /// Takes the account and its records out of this browser without saving:
  /// for when the session has ended and someone else wants to sign in.
  Future<void> forgetHere() => db.transaction(() async {
    await deleteAllRecords(db);
    await db.delete(db.onlineAccounts).go();
  });

  /// Deletes every record, here and online, older saves too. Online first:
  /// if that fails, nothing here is deleted.
  Future<void> deleteRecords() async {
    final a = await _mustBeSignedIn();
    final revision = await _asking(a.token, () => api.deleteSaves(a.token));
    await db.transaction(() async {
      await deleteAllRecords(db);
      await _match(revision, '', null);
    });
  }

  /// Deletes the account and every online copy. The records here stay.
  Future<void> deleteAccount() async {
    final a = await _mustBeSignedIn();
    await _asking(a.token, () => api.deleteAccount(a.token));
    await db.delete(db.onlineAccounts).go();
  }
}
