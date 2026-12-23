import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../money/categories.dart';
import '../money/dates.dart';
import '../money/duplicates.dart';
import '../money/spending.dart';
import 'database.dart';
import 'qr_rules.dart';
import 'stall_repo.dart';

/// How a transaction came in.
/// photo: a statement read from a photo on the phone.
enum TxSource { hand, csv, pdf, photo, sample }

/// A saved transaction: the money core's [Tx] plus where it came from.
class SavedTx {
  const SavedTx({
    required this.id,
    required this.tx,
    required this.bank,
    required this.source,
  });
  final int id;
  final Tx tx;
  final String bank;
  final TxSource source;

  /// [stall]: a business QR payment is linked to this row (decision B).
  factory SavedTx.fromRow(TxRow r, {bool stall = false}) => SavedTx(
    id: r.id,
    bank: r.bank,
    source: TxSource.values.asNameMap()[r.source] ?? TxSource.hand,
    tx: Tx(
      date: parseNightKey(r.date),
      description: r.description,
      sen: r.sen,
      dir: r.moneyIn ? Direction.moneyIn : Direction.moneyOut,
      category: Category.values.asNameMap()[r.category] ?? Category.others,
      leftOut: r.leftOut,
      stall: stall,
    ),
  );

  bool get isStall => tx.stall;

  String get key => statementKey(tx.date, tx.sen, tx.dir, tx.description);
}

/// A row about to be added: from a statement, the sample or typed by hand.
class NewTx {
  const NewTx({
    required this.date,
    required this.description,
    required this.sen,
    required this.dir,
    this.bank = '',
    Category? category,
  }) : _category = category;
  final DateTime date;
  final String description;
  final int sen;
  final Direction dir;
  final String bank;
  final Category? _category;

  Category get category => _category ?? categorize(description, dir);

  /// Same text as is saved (trimmed), so the duplicate check matches.
  String get key => statementKey(date, sen, dir, description.trim());
}

class MoneySettings {
  const MoneySettings({
    this.ownLimitSen,
    this.salaryThresholdSen = defaultSalaryThreshold,
  });
  final int? ownLimitSen;
  final int salaryThresholdSen;
}

class MoneyRepo {
  MoneyRepo(this.db);
  final AppDatabase db;

  /// Emits now, then again whenever transactions or QR payments change.
  /// (Same pattern as the other repos: plain table updates, no query-stream
  /// cache timers.)
  Stream<List<SavedTx>> watch() async* {
    yield await load();
    await for (final _ in db.tableUpdates(
      TableUpdateQuery.onAllTables([db.transactions, db.qrPayments]),
    )) {
      yield await load();
    }
  }

  /// Oldest first.
  Future<List<SavedTx>> load() async {
    final rows =
        await (db.select(db.transactions)..orderBy([
              (t) => OrderingTerm.asc(t.date),
              (t) => OrderingTerm.asc(t.id),
            ]))
            .get();
    final stall = {
      for (final q in await (db.select(
        db.qrPayments,
      )..where((q) => q.txId.isNotNull())).get())
        if (isBusiness(q)) q.txId!,
    };
    return [
      for (final r in rows) SavedTx.fromRow(r, stall: stall.contains(r.id)),
    ];
  }

  /// Adds rows and returns their new ids, in the same order.
  Future<List<int>> add(
    List<NewTx> rows, {
    required TxSource source,
    required DateTime now,
  }) {
    if (rows.any((r) => r.sen <= 0)) {
      throw ArgumentError('Amounts are always more than RM0.00');
    }
    return db.transaction(() async {
      final ids = <int>[];
      for (final r in rows) {
        ids.add(
          await db
              .into(db.transactions)
              .insert(
                TransactionsCompanion.insert(
                  date: nightKey(r.date),
                  description: r.description.trim(),
                  sen: r.sen,
                  moneyIn: r.dir == Direction.moneyIn,
                  category: r.category.name,
                  bank: Value(r.bank),
                  source: source.name,
                  sample: Value(source == TxSource.sample),
                  createdAt: now,
                ),
              ),
        );
      }
      return ids;
    });
  }

  /// Changes only what is given. The amount, words and date are for rows
  /// typed by hand: a statement row stays as the bank printed it.
  Future<void> change(
    int id, {
    Category? category,
    bool? leftOut,
    int? sen,
    String? description,
    DateTime? date,
  }) {
    if (sen != null && sen <= 0) {
      throw ArgumentError('Amounts are always more than RM0.00');
    }
    return (db.update(db.transactions)..where((t) => t.id.equals(id))).write(
      TransactionsCompanion(
        category: Value.absentIfNull(category?.name),
        leftOut: Value.absentIfNull(leftOut),
        sen: Value.absentIfNull(sen),
        description: Value.absentIfNull(description?.trim()),
        date: Value.absentIfNull(date == null ? null : nightKey(date)),
      ),
    );
  }

  Future<void> delete(int id) => _deleteTxs([id]);

  /// Removes every row uploaded for one bank or e-wallet.
  Future<void> deleteBank(String bank) async {
    final ids =
        await (db.selectOnly(db.transactions)
              ..addColumns([db.transactions.id])
              ..where(
                db.transactions.bank.equals(bank) &
                    db.transactions.source.isIn(['csv', 'pdf', 'photo']),
              ))
            .map((r) => r.read(db.transactions.id)!)
            .get();
    await _deleteTxs(ids);
  }

  /// QR payments that only came from these rows go with them; ones you
  /// added yourself (by hand or screenshot) stay, just unlinked.
  Future<void> _deleteTxs(List<int> ids) => db.transaction(() async {
    if (ids.isEmpty) return;
    await (db.delete(
      db.qrPayments,
    )..where((q) => q.txId.isIn(ids) & q.source.equals('statement'))).go();
    await (db.update(db.qrPayments)..where((q) => q.txId.isIn(ids))).write(
      const QrPaymentsCompanion(txId: Value(null)),
    );
    await (db.delete(db.transactions)..where((t) => t.id.isIn(ids))).go();
  });

  Future<void> clearSample() async {
    final ids =
        await (db.selectOnly(db.transactions)
              ..addColumns([db.transactions.id])
              ..where(db.transactions.sample.equals(true)))
            .map((r) => r.read(db.transactions.id)!)
            .get();
    await _deleteTxs(ids);
  }

  /// Replaces any old sample with a fresh one ending today.
  Future<void> loadSample(List<NewTx> rows, DateTime now) =>
      db.transaction(() async {
        await clearSample();
        await add(rows, source: TxSource.sample, now: now);
      });

  // ---- settings, kept on the profile row

  Future<MoneySettings> loadSettings() async => _settings(
    await (db.select(
      db.profiles,
    )..where((p) => p.id.equals(1))).getSingleOrNull(),
  );

  Stream<MoneySettings> watchSettings() async* {
    yield await loadSettings();
    await for (final _ in db.tableUpdates(
      TableUpdateQuery.onAllTables([db.profiles]),
    )) {
      yield await loadSettings();
    }
  }

  MoneySettings _settings(Profile? p) => p == null
      ? const MoneySettings()
      : MoneySettings(
          ownLimitSen: p.ownDailyLimitSen,
          salaryThresholdSen: p.salaryThresholdSen,
        );

  Future<void> saveSettings(MoneySettings s) => db
      .into(db.profiles)
      .insert(
        ProfilesCompanion.insert(
          id: const Value(1),
          ownDailyLimitSen: Value(s.ownLimitSen),
          salaryThresholdSen: Value(s.salaryThresholdSen),
        ),
        onConflict: DoUpdate(
          (_) => ProfilesCompanion(
            ownDailyLimitSen: Value(s.ownLimitSen),
            salaryThresholdSen: Value(s.salaryThresholdSen),
          ),
        ),
      );
}

final moneyRepoProvider = Provider<MoneyRepo>(
  (ref) => MoneyRepo(ref.watch(databaseProvider)),
);

final txsProvider = StreamProvider<List<SavedTx>>(
  (ref) => ref.watch(moneyRepoProvider).watch(),
);

final moneySettingsProvider = StreamProvider<MoneySettings>(
  (ref) => ref.watch(moneyRepoProvider).watchSettings(),
);

/// The month Money and the Money calendar show. Starts at today's month.
class MoneyMonth extends Notifier<DateTime> {
  @override
  DateTime build() {
    final t = ref.read(clockProvider)();
    return DateTime.utc(t.year, t.month);
  }

  void shift(int by) => state = DateTime.utc(state.year, state.month + by);
  void set(DateTime m) => state = DateTime.utc(m.year, m.month);
}

final moneyMonthProvider = NotifierProvider<MoneyMonth, DateTime>(
  MoneyMonth.new,
);
