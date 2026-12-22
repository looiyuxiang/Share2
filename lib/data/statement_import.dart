import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../money/categories.dart';
import '../money/dates.dart';
import '../money/duplicates.dart';
import 'database.dart';
import 'money_repo.dart';
import 'qr_rules.dart';

/// What a statement row also is, for the stall.
enum QrTag {
  /// Personal money only.
  none,

  /// A new stall QR payment.
  newPayment,

  /// The same payment as one already saved (from a screenshot, by hand or
  /// another statement): linked, never counted twice.
  sameAsSaved,
}

/// The counts after an import, for the message.
class ImportResult {
  const ImportResult({
    required this.added,
    required this.qrNew,
    required this.qrMatched,
  });
  final int added;
  final int qrNew;
  final int qrMatched;
}

QrSource _sourceOf(String s) => switch (s) {
  'screenshot' => QrSource.screenshot,
  'statement' => QrSource.statement,
  _ => QrSource.hand,
};

/// Statement rows have a date but no time: noon keeps them on that date's
/// night.
DateTime _noon(DateTime d) => DateTime(d.year, d.month, d.day, 12);

/// Adds statement rows to Money, and the ones that are stall QR payments to
/// the stall (step 5, "pull from e-wallet statements").
class StatementImporter {
  StatementImporter(this.db);
  final AppDatabase db;

  Future<bool> _stallSetUp() async =>
      (await (db.select(
        db.profiles,
      )..where((p) => p.id.equals(1))).getSingleOrNull())?.stallSetUp ??
      false;

  /// Pairs the stall QR rows among [rows] with saved QR payments that have
  /// no statement row yet. Returns row index → saved QR id, and the indexes
  /// of the stall QR rows.
  Future<(Map<int, int>, List<int>)> _pair(List<NewTx> rows) async {
    final qrRows = [
      for (var i = 0; i < rows.length; i++)
        if (isStallQrRow(rows[i].description, rows[i].dir)) i,
    ];
    if (qrRows.isEmpty || !await _stallSetUp()) return (<int, int>{}, <int>[]);
    final saved = [
      for (final q
          in await (db.select(db.qrPayments)..where(
                // A typed total is a whole night, never one payment.
                (q) =>
                    q.txId.isNull() &
                    q.sample.not() &
                    q.source.equals(qrTotalSource).not(),
              ))
              .get())
        QrSeen(
          id: '${q.id}',
          at: q.at,
          sen: q.sen,
          dir: q.moneyIn ? Direction.moneyIn : Direction.moneyOut,
          source: _sourceOf(q.source),
          hasTime: q.hasTime,
        ),
    ];
    final incoming = [
      for (final i in qrRows)
        QrSeen(
          id: '$i',
          at: _noon(rows[i].date),
          sen: rows[i].sen,
          dir: rows[i].dir,
          source: QrSource.statement,
          hasTime: false,
        ),
    ];
    final pairs = pairDuplicates(incoming, saved);
    return (
      {for (final e in pairs.entries) int.parse(e.key): int.parse(e.value)},
      qrRows,
    );
  }

  /// What each row will also be, for the review list.
  Future<List<QrTag>> tags(List<NewTx> rows) async {
    final (pairs, qrRows) = await _pair(rows);
    final qr = qrRows.toSet();
    return [
      for (var i = 0; i < rows.length; i++)
        pairs.containsKey(i)
            ? QrTag.sameAsSaved
            : qr.contains(i)
            ? QrTag.newPayment
            : QrTag.none,
    ];
  }

  Future<ImportResult> add(
    List<NewTx> rows, {
    required TxSource source,
    required DateTime now,
  }) => db.transaction(() async {
    final ids = await MoneyRepo(db).add(rows, source: source, now: now);
    final (pairs, qrRows) = await _pair(rows);
    var made = 0;
    for (final i in qrRows) {
      final r = rows[i];
      final match = pairs[i];
      if (match != null) {
        await (db.update(db.qrPayments)..where((q) => q.id.equals(match)))
            .write(QrPaymentsCompanion(txId: Value(ids[i])));
        continue;
      }
      final g = guessBusiness(r.description, r.dir, r.sen);
      await db
          .into(db.qrPayments)
          .insert(
            QrPaymentsCompanion.insert(
              at: _noon(r.date),
              night: nightKey(r.date),
              description: Value(r.description.trim()),
              sen: r.sen,
              moneyIn: r.dir == Direction.moneyIn,
              source: 'statement',
              guess: Value(g.guess.name),
              guessReason: Value(g.reason),
              hasTime: const Value(false),
              txId: Value(ids[i]),
            ),
          );
      made++;
    }
    return ImportResult(
      added: rows.length,
      qrNew: made,
      qrMatched: pairs.length,
    );
  });
}

final statementImporterProvider = Provider<StatementImporter>(
  (ref) => StatementImporter(ref.watch(databaseProvider)),
);
