import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';

import 'database.dart';

/// A backup file: every record on the phone, as JSON. Restoring replaces
/// everything. This phone's own settings (the app lock) are never in it.
///
/// {"app": "share2_money", "format": 1, "schema": 8, "made": "...",
///  "tables": {"transactions": [{"id": 1, "date": "2026-12-01", ...}], ...}}
const backupApp = 'share2_money';
const backupFormat = 1;

/// Tables that stay with the phone.
const notBackedUp = {'device_settings', 'online_accounts'};

/// Why a file can't be restored. Nothing on the phone is changed.
enum BackupProblem {
  /// Not a Share2 Money backup.
  notBackup,

  /// Made by a newer version of the app.
  tooNew,

  /// A Share2 Money backup, but something in it is broken.
  damaged,
}

class BackupException implements Exception {
  const BackupException(this.problem);
  final BackupProblem problem;
  @override
  String toString() => 'BackupException($problem)';
}

/// What a backup holds, to show before restoring.
class BackupInfo {
  const BackupInfo({
    required this.made,
    required this.transactions,
    required this.stallNights,
    required this.qrPayments,
    required this.bills,
  });
  final DateTime made;
  final int transactions;
  final int stallNights;
  final int qrPayments;
  final int bills;
}

Iterable<TableInfo<Table, dynamic>> _tables(AppDatabase db) =>
    db.allTables.where((t) => !notBackedUp.contains(t.actualTableName));

Future<String> makeBackup(AppDatabase db, DateTime now) async {
  final tables = <String, List<Map<String, Object?>>>{};
  for (final t in _tables(db)) {
    final rows = await db
        .customSelect('SELECT * FROM "${t.actualTableName}"')
        .get();
    tables[t.actualTableName] = [for (final r in rows) r.data];
  }
  return jsonEncode({
    'app': backupApp,
    'format': backupFormat,
    'schema': db.schemaVersion,
    'made': now.toIso8601String(),
    'tables': tables,
  });
}

/// A fingerprint of every record in [backup]: the same records always give
/// the same one, whenever the backup was made. A column still at its default
/// is left out, so a newer app version adding a column changes nothing.
String recordsHash(AppDatabase db, String backup) {
  final b = _parse(db, backup);
  final tables = <String, Object?>{};
  for (final t in _tables(db)) {
    final rows = b.tables[t.actualTableName] ?? const [];
    if (rows.isEmpty) continue;
    final defaults = {
      for (final c in t.$columns) c.name: _sqlDefault(c.defaultValue),
    };
    tables[t.actualTableName] = [
      for (final r in rows)
        {
          for (final c in t.$columns)
            if (r.containsKey(c.name) && r[c.name] != defaults[c.name])
              c.name: r[c.name],
        },
    ];
  }
  if (tables.isEmpty) return '';
  return sha256.convert(utf8.encode(jsonEncode(tables))).toString();
}

/// The default as the database stores it; null when there is none.
Object? _sqlDefault(Expression<Object>? e) => switch (e) {
  Constant<Object>(value: final bool v) => v ? 1 : 0,
  Constant<Object>(:final value) => value,
  _ => null,
};

/// Deletes every record (Me → Your data). This phone's settings, such as
/// the app lock, stay.
Future<void> deleteAllRecords(AppDatabase db) => db.transaction(() async {
  for (final t in _tables(db).toList().reversed) {
    await db.delete(t).go();
  }
});

/// Checks [text] against this app's tables. Throws [BackupException].
({DateTime made, Map<String, List<Map<String, Object?>>> tables}) _parse(
  AppDatabase db,
  String text,
) {
  Object? json;
  try {
    json = jsonDecode(text);
  } on FormatException {
    throw const BackupException(BackupProblem.notBackup);
  }
  if (json is! Map || json['app'] != backupApp) {
    throw const BackupException(BackupProblem.notBackup);
  }
  final format = json['format'], schema = json['schema'];
  if (format is! int || schema is! int) {
    throw const BackupException(BackupProblem.damaged);
  }
  if (format > backupFormat || schema > db.schemaVersion) {
    throw const BackupException(BackupProblem.tooNew);
  }
  final made = DateTime.tryParse('${json['made']}');
  final raw = json['tables'];
  if (made == null || raw is! Map) {
    throw const BackupException(BackupProblem.damaged);
  }
  final known = {
    for (final t in _tables(db))
      t.actualTableName: {for (final c in t.$columns) c.name},
  };
  final tables = <String, List<Map<String, Object?>>>{};
  for (final MapEntry(:key, :value) in raw.entries) {
    final cols = known[key];
    if (cols == null || value is! List) {
      throw const BackupException(BackupProblem.damaged);
    }
    tables[key as String] = [
      for (final row in value)
        if (row is Map &&
            row.keys.every(cols.contains) &&
            row.values.every((v) => v == null || v is int || v is String))
          row.cast<String, Object?>()
        else
          throw const BackupException(BackupProblem.damaged),
    ];
  }
  return (made: made, tables: tables);
}

/// What [text] holds. Throws [BackupException].
BackupInfo readBackupInfo(AppDatabase db, String text) {
  final b = _parse(db, text);
  int count(String t) => b.tables[t]?.length ?? 0;
  return BackupInfo(
    made: b.made,
    transactions: count('transactions'),
    stallNights: {
      for (final s in b.tables['stalls'] ?? const []) s['night'],
    }.length,
    qrPayments: count('qr_payments'),
    bills: count('bills'),
  );
}

/// Replaces every record with the backup's, in one go: if anything in it is
/// broken, nothing on the phone changes. Throws [BackupException].
Future<void> restoreBackup(AppDatabase db, String text) async {
  final b = _parse(db, text);
  final tables = _tables(db).toList();
  try {
    await db.transaction(() async {
      // Rows may point at rows further down the file.
      await db.customStatement('PRAGMA defer_foreign_keys = ON');
      for (final t in tables.reversed) {
        await db.delete(t).go();
      }
      for (final t in tables) {
        for (final row
            in b.tables[t.actualTableName] ?? const <Map<String, Object?>>[]) {
          if (row.isEmpty) continue;
          final cols = row.keys.map((c) => '"$c"').join(', ');
          final marks = List.filled(row.length, '?').join(', ');
          await db.customInsert(
            'INSERT INTO "${t.actualTableName}" ($cols) VALUES ($marks)',
            variables: [for (final v in row.values) Variable<Object>(v)],
            updates: {t},
          );
        }
      }
    });
  } on BackupException {
    rethrow;
  } catch (_) {
    // A missing column, a wrong type, a broken link: the transaction is
    // rolled back.
    throw const BackupException(BackupProblem.damaged);
  }
}
