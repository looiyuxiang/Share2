import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/strings.dart';
import '../../app/usage.dart';
import '../../data/backup.dart';
import '../../data/database.dart';
import '../../data/exports.dart';
import '../../data/lock_repo.dart';
import '../../data/money_repo.dart';
import '../../data/stall_repo.dart';
import '../../money/dates.dart';
import '../../online/online_saver.dart';
import '../common/fields.dart';
import '../stall/stall_book.dart';

/// Saves a file where the seller picks (Drive, Downloads...). False when
/// they cancel. Swapped out in tests.
typedef FileSaver =
    Future<bool> Function(String name, Uint8List bytes, String mime);

final fileSaverProvider = Provider<FileSaver>(
  (ref) =>
      (name, bytes, mime) async =>
          await FilePicker.saveFile(
            fileName: name,
            bytes: bytes,
            mimeType: mime,
          ) !=
          null,
);

/// Picks a backup file. Swapped out in tests.
final backupPickerProvider =
    Provider<Future<({String name, Uint8List bytes})?> Function()>(
      (ref) => () async {
        final f = await FilePicker.pickFile();
        if (f == null) return null;
        return (name: f.name, bytes: await f.xFile.readAsBytes());
      },
    );

/// Me → Backup and export.
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  bool _busy = false;

  void _say(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  /// Runs [job] with the buttons off, and says what went wrong if it fails.
  Future<void> _run(Future<void> Function() job) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await job();
    } on BackupException catch (e) {
      _say(switch (e.problem) {
        BackupProblem.notBackup => S.notBackup,
        BackupProblem.tooNew => S.backupTooNew,
        BackupProblem.damaged => S.backupDamaged,
      });
    } catch (_) {
      _say(S.saveFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool> _save(String name, String text, String mime) => ref.read(
    fileSaverProvider,
  )(name, Uint8List.fromList(utf8.encode(text)), mime);

  Future<void> _backup() => _run(() async {
    final now = ref.read(clockProvider)();
    final json = await makeBackup(ref.read(databaseProvider), now);
    if (!await _save(
      'share2-money-backup-${nightKey(now)}.json',
      json,
      'application/json',
    )) {
      return;
    }
    await ref.read(lockRepoProvider).markBackup(now);
    if (mounted) ref.read(usageProvider).count(UsageEvent.backupSaved);
    _say(S.backupSaved);
  });

  Future<void> _restore() => _run(() async {
    final f = await ref.read(backupPickerProvider)();
    if (f == null) return;
    final String text;
    try {
      text = utf8.decode(f.bytes);
    } on FormatException {
      throw const BackupException(BackupProblem.notBackup);
    }
    final db = ref.read(databaseProvider);
    final info = readBackupInfo(db, text);
    if (!mounted) return;
    final go = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        content: Text(
          S.restoreAsk(
            '${dayLabel(info.made, year: true)}, ${timeLabel(info.made)}',
            info.transactions,
            info.stallNights,
            info.bills,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(S.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(S.restore),
          ),
        ],
      ),
    );
    if (go != true) return;
    await restoreBackup(db, text);
    // The records now are the file's, so it is their backup.
    await ref.read(lockRepoProvider).markBackup(info.made);
    _say(S.restored);
  });

  Future<void> _export(String what, Future<String> Function() csv) =>
      _run(() async {
        final now = ref.read(clockProvider)();
        // The BOM tells Excel the file is UTF-8.
        if (await _save(
          'share2-money-$what-${nightKey(now)}.csv',
          '﻿${await csv()}',
          'text/csv',
        )) {
          _say(S.exportSaved);
        }
      });

  @override
  Widget build(BuildContext context) {
    final last = ref.watch(deviceSettingsProvider).value?.lastBackupAt;
    final db = ref.read(databaseProvider);
    return Scaffold(
      appBar: AppBar(title: Text(S.backupTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Working(
              ref.watch(canSaveOnlineProvider) ? S.backupWhyWeb : S.backupWhy,
            ),
            const SizedBox(height: 12),
            Text(
              last == null
                  ? S.noBackupYet
                  : S.lastBackup(
                      '${dayLabel(last, year: true)}, ${timeLabel(last)}',
                    ),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            MainButton(
              label: S.makeBackup,
              icon: Icons.save_alt,
              onPressed: _busy ? null : _backup,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: _busy ? null : _restore,
              icon: const Icon(Icons.restore),
              label: Text(S.restoreBackup, textAlign: TextAlign.center),
            ),
            const SizedBox(height: 12),
            Card(
              child: ExpansionTile(
                leading: const Icon(Icons.table_view_outlined),
                title: Text(S.exportCsv),
                children: [
                  ListTile(
                    title: Text(S.exportTxs),
                    trailing: const Icon(Icons.download_outlined),
                    enabled: !_busy,
                    onTap: () => _export(
                      'transactions',
                      () async => transactionsCsv(await MoneyRepo(db).load()),
                    ),
                  ),
                  ListTile(
                    title: Text(S.exportNights),
                    trailing: const Icon(Icons.download_outlined),
                    enabled: !_busy,
                    onTap: () => _export(
                      'stall-nights',
                      () async => stallNightsCsv(
                        StallBook.from(await StallRepo(db).load()),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
