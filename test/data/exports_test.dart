import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/data/database.dart';
import 'package:share2_money/data/exports.dart';
import 'package:share2_money/data/money_repo.dart';
import 'package:share2_money/data/stall_repo.dart';
import 'package:share2_money/features/stall/stall_book.dart';
import 'package:share2_money/money/categories.dart';
import 'package:share2_money/money/dates.dart';

void main() {
  test('amounts for spreadsheets: 2 decimals, no RM, no commas', () {
    expect(csvAmount(123450), '1234.50');
    expect(csvAmount(5), '0.05');
    expect(csvAmount(0), '0.00');
    expect(csvAmount(-1200), '-12.00');
  });

  test('cells: quotes and commas escaped; formulas never run', () {
    expect(csvCell('GRAB RIDE'), 'GRAB RIDE');
    expect(csvCell('Ali, Abu'), '"Ali, Abu"');
    expect(csvCell('6" pizza'), '"6"" pizza"');
    expect(csvCell('=HYPERLINK("x")'), '"\'=HYPERLINK(""x"")"');
    expect(csvCell('-5 refund'), "'-5 refund");
    expect(csvCell('@SUM(A1)'), "'@SUM(A1)");
    expect(csvCell(40), '40');
    expect(csvCell(null), '');
  });

  test(
    'transactions: one row each, in and out columns, counted or not',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = MoneyRepo(db);
      await repo.add(
        [
          NewTx(
            date: day(2026, 12, 1),
            description: 'GRAB RIDE',
            sen: 1500,
            dir: Direction.moneyOut,
            bank: 'Maybank',
          ),
          NewTx(
            date: day(2026, 12, 2),
            description: 'SALARY DEC',
            sen: 300000,
            dir: Direction.moneyIn,
            bank: 'Maybank',
          ),
        ],
        source: TxSource.csv,
        now: DateTime(2026, 12, 3),
      );
      final csv = transactionsCsv(await repo.load());
      expect(
        csv,
        'Date,Description,Money in (RM),Money out (RM),Category,Bank,'
        'Counted in totals\r\n'
        '2026-12-01,GRAB RIDE,,15.00,Transport,Maybank,Yes\r\n'
        '2026-12-02,SALARY DEC,3000.00,,Income,Maybank,Yes\r\n',
      );
    },
  );

  test('stall nights: the same numbers as the night\'s working', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = StallRepo(db);
    await repo.saveSetup(
      stallName: 'Matcha Kita',
      product: 'Matcha',
      places: const [PlaceDraft(name: 'Taman Melati', feeSen: 1500)],
    );
    final place = (await repo.load()).places.single;
    final id = await repo.startStall(
      night: day(2026, 12, 15),
      placeId: place.id,
      floatStartSen: 5000,
      feeSen: 1500,
      now: DateTime(2026, 12, 15, 19),
    );
    await repo.packUp(
      stallId: id,
      floatEndSen: 32050,
      qrTotalSen: 840,
      cashForSuppliesSen: 0,
      feeFromBox: false,
      goodsCostSen: 10000,
      now: DateTime(2026, 12, 15, 23),
    );
    await repo.updateStall(
      (await repo.load()).stalls.single.copyWith(sold: 40),
    );
    final csv = stallNightsCsv(StallBook.from(await repo.load()));
    final lines = csv.split('\r\n');
    expect(
      lines[1],
      '2026-12-15,Taman Melati,40,270.50,8.40,15.00,0.00,100.00,0.00,0.00,115.00,163.90,',
    );
  });
}
