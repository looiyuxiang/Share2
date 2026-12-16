import 'package:flutter_test/flutter_test.dart';
import 'package:share2_money/money/categories.dart';
import 'package:share2_money/money/dates.dart';
import 'package:share2_money/money/spending.dart';

Tx out(DateTime d, int sen, Category c, [String desc = 'x']) => Tx(
  date: d,
  description: desc,
  sen: sen,
  dir: Direction.moneyOut,
  category: c,
);
Tx inc(
  DateTime d,
  int sen, [
  String desc = 'x',
  Category c = Category.income,
]) => Tx(
  date: d,
  description: desc,
  sen: sen,
  dir: Direction.moneyIn,
  category: c,
);

void main() {
  // Same transactions as the HTML limitInfo() run in Node.
  final txs = [
    inc(day(2026, 9, 25), 300000, 'GAJI'),
    out(day(2026, 9, 26), 80000, Category.rent, 'SEWA'),
    out(day(2026, 9, 27), 12345, Category.bills, 'TNB'),
    inc(day(2026, 10, 25), 310001, 'GAJI'),
    out(day(2026, 10, 26), 80000, Category.rent, 'SEWA'),
    out(day(2026, 10, 5), 4000, Category.food, 'NASI'),
    inc(day(2026, 11, 2), 20000, 'X'),
    out(day(2026, 11, 3), 5000, Category.topUp, 'reload'),
  ];

  group('totals', () {
    test('top-ups and left-out rows never count', () {
      final t = totals([
        ...txs.where((t) => t.date.month == 11),
        Tx(
          date: day(2026, 11, 4),
          description: 'x',
          sen: 999,
          dir: Direction.moneyOut,
          category: Category.food,
          leftOut: true,
        ),
      ]);
      expect(t.moneyIn, 20000);
      expect(t.moneyOut, 0);
      expect(t.working, 'Net RM200.00 = in RM200.00 − out RM0.00');
    });
  });

  group('daily limit (matches HTML limitInfo)', () {
    test('auto: 70% × (average income − fixed bills) ÷ 30', () {
      final l = dailyLimit(txs);
      expect(l.sen, 5106);
      expect(
        l.working,
        '70% × (average income RM3,050.01 − fixed bills RM861.73) ÷ 30 days',
      );
    });

    test('your own limit wins', () {
      expect(dailyLimit(txs, ownLimit: 4000).sen, 4000);
    });

    test('starting limit with no income months', () {
      final l = dailyLimit([out(day(2026, 1, 1), 100, Category.food)]);
      expect(l.sen, 5000);
      expect(
        l.working,
        'a starting limit of RM50.00 (add your income to tune it)',
      );
    });
  });

  group('money calendar colours (matches HTML dayColour)', () {
    final map = dayMoney(inMonth(txs, 2026, 10));

    test('salary, rent-only and normal days', () {
      expect(dayColour(map[day(2026, 10, 25)], 5106), DayColour.salary);
      expect(
        dayColour(map[day(2026, 10, 26)], 5106),
        DayColour.none,
      ); // rent doesn't count
      expect(dayColour(map[day(2026, 10, 5)], 5106), DayColour.normal);
      expect(dayColour(map[day(2026, 10, 6)], 5106), DayColour.none);
    });

    test('over the limit is red; exactly the limit is not', () {
      final m = dayMoney([
        out(day(2026, 10, 1), 5107, Category.food),
        out(day(2026, 10, 2), 5106, Category.food),
      ]);
      expect(dayColour(m[day(2026, 10, 1)], 5106), DayColour.over);
      expect(dayColour(m[day(2026, 10, 2)], 5106), DayColour.normal);
    });

    test('a small income with a salary word is a salary day', () {
      final m = dayMoney([inc(day(2026, 10, 1), 100, 'ELAUN PPS')]);
      expect(m[day(2026, 10, 1)]!.salary, isTrue);
    });
  });

  group('spending chip compares the same days (bug 6)', () {
    final s = [
      out(day(2026, 11, 2), 3000, Category.food),
      out(day(2026, 11, 20), 90000, Category.shopping),
      out(day(2026, 12, 1), 2000, Category.food),
      out(day(2026, 12, 3), 2500, Category.food),
    ];

    test('3 December against 1 to 3 November, not all of November', () {
      final c = spendingChange(s, 2026, 12, throughDay: 3);
      expect(c.now, 4500);
      expect(c.before, 3000);
      expect(c.percent, 50);
      expect(
        c.working,
        'Spending up 50% on days 1 to 3 of last month: (RM45.00 − RM30.00) ÷ RM30.00',
      );
    });

    test('31 March against all 28 days of February', () {
      final c = spendingChange(
        [
          out(day(2027, 2, 28), 1000, Category.food),
          out(day(2027, 3, 31), 500, Category.food),
        ],
        2027,
        3,
      );
      expect(c.days, 31);
      expect(c.before, 1000);
      expect(c.percent, -50);
      expect(c.beforeMonth, 2);
    });

    test('January compares with December of the year before', () {
      final c = spendingChange(
        [out(day(2026, 12, 2), 1000, Category.food)],
        2027,
        1,
        throughDay: 5,
      );
      expect(c.beforeYear, 2026);
      expect(c.before, 1000);
      expect(c.percent, -100);
    });

    test('nothing last month: no chip', () {
      expect(spendingChange(s, 2026, 11).working, isNull);
    });
  });
}
