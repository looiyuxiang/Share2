import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/data/database.dart';
import 'package:share2_money/data/money_repo.dart';
import 'package:share2_money/data/stall_repo.dart';
import 'package:share2_money/features/money/sample_money.dart';
import 'package:share2_money/features/stall/sample_stall.dart';
import 'package:share2_money/money/categories.dart';
import 'package:share2_money/money/dates.dart';

final now = DateTime(2026, 12, 16, 19);

void main() {
  late AppDatabase db;
  late MoneyRepo repo;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = MoneyRepo(db);
  });
  tearDown(() => db.close());

  test('adds rows with a guessed category, in sen, oldest first', () async {
    await repo.add(
      [
        NewTx(
          date: day(2026, 12, 2),
          description: 'GrabFood',
          sen: 2340,
          dir: Direction.moneyOut,
          bank: 'TNG eWallet',
        ),
        NewTx(
          date: day(2026, 12, 1),
          description: 'Gaji Disember',
          sen: 250000,
          dir: Direction.moneyIn,
        ),
      ],
      source: TxSource.csv,
      now: now,
    );
    final all = await repo.load();
    final sorted = await repo.watch().first;
    expect(all, hasLength(2));
    expect(sorted.first.tx.description, 'Gaji Disember');
    expect(sorted.first.tx.category, Category.income);
    expect(sorted.last.tx.category, Category.food);
    expect(sorted.last.tx.sen, 2340);
    expect(sorted.last.bank, 'TNG eWallet');
    expect(sorted.last.source, TxSource.csv);
  });

  test('change category, leave out, delete', () async {
    await repo.add(
      [
        NewTx(
          date: day(2026, 12, 2),
          description: 'To my ASB',
          sen: 50000,
          dir: Direction.moneyOut,
        ),
      ],
      source: TxSource.hand,
      now: now,
    );
    final id = (await repo.load()).single.id;
    await repo.change(id, category: Category.topUp, leftOut: true);
    final t = (await repo.load()).single.tx;
    expect(t.category, Category.topUp);
    expect(t.leftOut, isTrue);
    expect(t.counts, isFalse);
    await repo.delete(id);
    expect(await repo.load(), isEmpty);
  });

  test(
    'fix a row typed by hand: amount, note and day; the rest stays',
    () async {
      final [id] = await repo.add(
        [
          NewTx(
            date: day(2026, 12, 2),
            description: '',
            sen: 1250,
            dir: Direction.moneyOut,
            category: Category.food,
          ),
        ],
        source: TxSource.hand,
        now: now,
      );
      await repo.change(id, sen: 2100, date: day(2026, 12, 3));
      await repo.change(id, description: ' Nasi lemak ');
      final tx = (await repo.load()).single.tx;
      expect(
        (tx.sen, tx.date, tx.description, tx.category, tx.dir),
        (
          2100,
          day(2026, 12, 3),
          'Nasi lemak',
          Category.food,
          Direction.moneyOut,
        ),
      );
      expect(() => repo.change(id, sen: 0), throwsArgumentError);
      expect((await repo.load()).single.tx.sen, 2100);
    },
  );

  test('remove a bank takes only its uploaded rows', () async {
    NewTx row(String bank) => NewTx(
      date: day(2026, 12, 2),
      description: 'Tealive',
      sen: 990,
      dir: Direction.moneyOut,
      bank: bank,
    );
    await repo.add(
      [row('Maybank'), row('CIMB')],
      source: TxSource.pdf,
      now: now,
    );
    await repo.add([row('Maybank')], source: TxSource.hand, now: now);
    await repo.deleteBank('Maybank');
    final left = await repo.load();
    expect(left.map((s) => (s.bank, s.source)), [
      ('CIMB', TxSource.pdf),
      ('Maybank', TxSource.hand),
    ]);
  });

  test('sample statements load, reload without doubling, and clear', () async {
    await repo.add(
      [
        NewTx(
          date: day(2026, 12, 2),
          description: 'Mine',
          sen: 100,
          dir: Direction.moneyOut,
        ),
      ],
      source: TxSource.hand,
      now: now,
    );
    final rows = sampleMoney(now);
    await repo.loadSample(rows, now);
    await repo.loadSample(rows, now);
    expect(await repo.load(), hasLength(rows.length + 1));
    await repo.clearSample();
    expect((await repo.load()).single.tx.description, 'Mine');
  });

  test(
    'money settings live on the profile and survive the sample stall',
    () async {
      expect((await repo.watchSettings().first).salaryThresholdSen, 50000);
      await repo.saveSettings(
        const MoneySettings(ownLimitSen: 4000, salaryThresholdSen: 80000),
      );
      final stall = StallRepo(db);
      await loadSampleStall(stall, now);
      await stall.clearSample();
      final s = await repo.watchSettings().first;
      expect(s.ownLimitSen, 4000);
      expect(s.salaryThresholdSen, 80000);
      final profile = (await stall.load()).profile;
      expect(profile.stallSetUp, isFalse);
      expect(profile.stallName, '');

      // Back to auto.
      await repo.saveSettings(const MoneySettings());
      expect((await repo.watchSettings().first).ownLimitSen, isNull);
    },
  );

  test('sample statements: same every time, three months up to today', () {
    final a = sampleMoney(now), b = sampleMoney(now);
    expect([for (final r in a) r.key], [for (final r in b) r.key]);
    expect(a.first.date, day(2026, 10, 1));
    expect(a.last.date, day(2026, 12, 16));
    expect(a.every((r) => r.sen > 0), isTrue);
    // Two salaries so far (25 Oct and 25 Nov); December's is not due yet.
    expect(a.where((r) => r.description.startsWith('SALARY')), hasLength(2));
    // Monday reloads are top-ups both ways, so they never count.
    expect(
      a
          .where(
            (r) =>
                r.description.contains('RELOAD') ||
                r.description.startsWith('Reload'),
          )
          .every((r) => r.category == Category.topUp),
      isTrue,
    );
  });

  test('the duplicate key matches a saved row with spaces around it', () async {
    final typed = NewTx(
      date: day(2026, 12, 1),
      description: '  Kopi ',
      sen: 300,
      dir: Direction.moneyOut,
    );
    await repo.add([typed], source: TxSource.hand, now: now);
    expect((await repo.load()).single.key, typed.key);
  });

  test('RM0.00 is never saved', () async {
    expect(
      () => repo.add(
        [
          NewTx(
            date: day(2026, 12, 1),
            description: 'Test',
            sen: 0,
            dir: Direction.moneyOut,
          ),
        ],
        source: TxSource.hand,
        now: now,
      ),
      throwsArgumentError,
    );
    expect(await repo.load(), isEmpty);
  });
}
