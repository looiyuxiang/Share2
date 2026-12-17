import 'package:flutter_test/flutter_test.dart';
import 'package:share2_money/money/categories.dart';
import 'package:share2_money/money/dates.dart';
import 'package:share2_money/money/insights.dart';
import 'package:share2_money/money/spending.dart';

Tx out(
  int d,
  String desc,
  int sen,
  Category c, {
  int m = 12,
  bool leftOut = false,
}) => Tx(
  date: day(2026, m, d),
  description: desc,
  sen: sen,
  dir: Direction.moneyOut,
  category: c,
  leftOut: leftOut,
);

// 1 Dec 2026 is a Tuesday. Days 1–16 have 4 weekend days (5, 6, 12, 13)
// and 12 weekdays.
final txs = [
  out(15, 'NETFLIX.COM', 5500, Category.fun, m: 11),
  Tx(
    date: day(2026, 12, 1),
    description: 'SALARY ABC',
    sen: 300000,
    dir: Direction.moneyIn,
    category: Category.income,
  ),
  out(1, 'DUITNOW TRF RENT', 70000, Category.rent),
  out(2, 'Tealive', 1000, Category.food),
  out(3, 'TNG RELOAD', 10000, Category.topUp), // never counts
  out(4, 'NETFLIX.COM', 5500, Category.bills),
  out(5, 'Sushi King', 6000, Category.food),
  out(6, 'Shopee', 2000, Category.shopping),
  out(7, 'To my ASB', 50000, Category.transfers, leftOut: true),
];

void main() {
  test('where it went: counted money out by category, biggest first', () {
    final w = whereItWent(inMonth(txs, 2026, 12));
    expect(
      [for (final c in w) (c.category, c.sen)],
      [
        (Category.rent, 70000),
        (Category.food, 7000),
        (Category.bills, 5500),
        (Category.shopping, 2000),
      ],
    );
  });

  test('percent rounds like the HTML and survives zero', () {
    expect(percent(70000, 84500), 83); // 82.84
    expect(percent(1, 200), 1); // 0.5 rounds up
    expect(percent(5, 0), 0);
  });

  test('the numbers for a month, each with its working', () {
    final n = theNumbers(
      txs,
      y: 2026,
      m: 12,
      days: 16,
      limit: const DailyLimit(5000, 'test'),
    );
    expect(
      {for (final i in n) i.title: i.text},
      {
        // in 300000, out 70000 + 1000 + 5500 + 6000 + 2000 = 84500
        'Savings rate':
            'You kept 72% of your income: net RM2,155.00 ÷ income RM3,000.00.',
        'Biggest category':
            'Rent & home took RM700.00, which is 83% of RM845.00 spent.',
        // weekend 8000 ÷ 4 = 2000; weekday 76500 ÷ 12 = 6375; 2000 ÷ 6375 = 0.31
        'Weekend vs weekday':
            'On weekends you spend RM20.00 a day (RM80.00 ÷ 4 days), against '
            'RM63.75 on weekdays (RM765.00 ÷ 12 days): 0.3×.',
        'Eating out': 'Food and drinks cost RM70.00, 8% of RM845.00 spent.',
        'Fixed commitments':
            'Rent and bills took RM755.00, 89% of spending. Day-to-day '
            'spending was RM90.00 = RM845.00 − RM755.00.',
        // 5 Dec: RM60.00 > RM50.00. 1 Dec is a salary day; 4 Dec is all bills.
        'Over-limit days':
            '1 red day this month, each above your daily limit of RM50.00.',
        'Regular payments':
            'These came out in two or more months: NETFLIX.COM.',
      },
    );
  });

  test('spending more than came in says so, with the working', () {
    final n = theNumbers(
      [
        Tx(
          date: day(2026, 12, 1),
          description: 'Gaji',
          sen: 10000,
          dir: Direction.moneyIn,
          category: Category.income,
        ),
        out(2, 'Lotus', 15000, Category.groceries),
      ],
      y: 2026,
      m: 12,
      days: 31,
      limit: const DailyLimit(5000, 'test'),
    );
    expect(
      n.first.text,
      'You spent more than came in: net −RM50.00 ÷ income RM100.00 = −50%.',
    );
  });

  test('a month with nothing still gives the red-day count only', () {
    final n = theNumbers(
      const [],
      y: 2026,
      m: 12,
      days: 16,
      limit: const DailyLimit(5000, 'test'),
    );
    expect(n.map((i) => i.title), ['Over-limit days']);
  });

  test('merchant key drops brackets and long numbers', () {
    expect(
      merchantKey('DuitNow TRF FROM KAVIN (makan) 123456'),
      'DUITNOW TRF FROM KAVIN',
    );
  });

  test('weekend vs weekday counts only the days so far', () {
    // 7 Dec 2026 is a Monday: days 1–7 have 2 weekend days (5, 6).
    final n = theNumbers(
      [
        out(1, 'Kedai', 7000, Category.others), // Tue
        out(6, 'Sushi King', 10000, Category.food), // Sun
        out(12, 'Imported ahead', 20000, Category.food), // Sat, not yet
      ],
      y: 2026,
      m: 12,
      days: 7,
      limit: const DailyLimit(5000, 'test'),
    );
    final w = n.firstWhere((i) => i.title == 'Weekend vs weekday');
    // weekend 10000 ÷ 2 = 5000; weekday 7000 ÷ 5 = 1400; 5000 ÷ 1400 = 3.57
    expect(
      w.text,
      'On weekends you spend RM50.00 a day (RM100.00 ÷ 2 days), against '
      'RM14.00 on weekdays (RM70.00 ÷ 5 days): 3.6×.',
    );
  });

  group('regular payments', () {
    String? regular(List<Tx> rows) {
      final n = theNumbers(
        rows,
        y: 2026,
        m: 12,
        days: 31,
        limit: const DailyLimit(5000, 'test'),
      );
      return n.where((i) => i.title == 'Regular payments').firstOrNull?.text;
    }

    test('a name starting with brackets still matches itself', () {
      expect(
        regular([
          out(15, '(POS) NETFLIX', 5500, Category.fun, m: 11),
          out(15, '(POS) NETFLIX', 5500, Category.fun),
        ]),
        'These came out in two or more months: (POS) NETFLIX.',
      );
    });

    test('rows left out of totals do not count', () {
      expect(
        regular([
          out(15, 'NETFLIX.COM', 5500, Category.fun, m: 11, leftOut: true),
          out(15, 'NETFLIX.COM', 5500, Category.fun),
        ]),
        isNull,
      );
    });

    test('the same merchant is listed once', () {
      expect(
        regular([
          out(15, 'NETFLIX.COM', 5500, Category.fun, m: 11),
          out(15, 'NETFLIX.COM', 5500, Category.fun),
          out(16, 'NETFLIX.COM KL', 5500, Category.fun),
        ]),
        'These came out in two or more months: NETFLIX.COM.',
      );
    });
  });
}
