import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/data/money_repo.dart';
import 'package:share2_money/features/calendar/money_calendar.dart';
import 'package:share2_money/features/calendar/stall_calendar.dart';
import 'package:share2_money/features/money/all_tx_screen.dart';
import 'package:share2_money/money/categories.dart';
import 'package:share2_money/money/dates.dart';
import 'package:share2_money/money/spending.dart';
import 'package:share2_money/money/stall.dart';

void main() {
  group('stall day marks', () {
    final d = day(2026, 12, 1);
    NightResult sold(int floatEnd) => calcNight(
      date: d,
      stalls: [StallEntry(floatStart: 5000, floatEnd: floatEnd, fee: 1000)],
    );

    test('untung, rugi, broke even', () {
      // Cash sales = float end − float start; profit = sales − RM10.00 fee.
      expect(stallDayMark(sold(9000), resting: false), StallDayMark.untung);
      expect(stallDayMark(sold(5500), resting: false), StallDayMark.rugi);
      expect(stallDayMark(sold(6000), resting: false), StallDayMark.even);
    });

    test('rest day, and nothing on an empty day', () {
      expect(stallDayMark(null, resting: true), StallDayMark.rest);
      expect(stallDayMark(null, resting: false), StallDayMark.none);
      // A night with a stall but nothing counted yet is not a rest day.
      expect(
        stallDayMark(calcNight(date: d), resting: false),
        StallDayMark.none,
      );
    });

    test('a rest day with a cost still shows the cost, not rest', () {
      final ice = calcNight(date: d, qrOut: 3000, resting: true);
      expect(stallDayMark(ice, resting: true), StallDayMark.rugi);
    });
  });

  group('money day marks and verdicts', () {
    DayMoney spent(int out, {int fixed = 0, bool salary = false}) =>
        DayMoney()
          ..moneyOut = out
          ..fixed = fixed
          ..salary = salary;

    test('a mark for every colour, so colour is never the only signal', () {
      expect(moneyDayMark(DayColour.salary), r'$');
      expect(moneyDayMark(DayColour.normal), '•');
      expect(moneyDayMark(DayColour.over), '!');
      expect(moneyDayMark(DayColour.none), '');
    });

    test('over the limit, with the working', () {
      expect(
        dayVerdict(spent(8000), 5000),
        'Over your limit by RM30.00 = RM80.00 − RM50.00.',
      );
    });

    test('within the limit, with the working', () {
      expect(
        dayVerdict(spent(2000), 5000),
        'Within your limit, RM30.00 to spare = RM50.00 − RM20.00.',
      );
    });

    test('fixed bills are left out and said so', () {
      expect(
        dayVerdict(spent(72000, fixed: 70000), 5000),
        'Within your limit, RM30.00 to spare = RM50.00 − RM20.00. '
        'Fixed bills of RM700.00 are not counted.',
      );
      expect(
        dayVerdict(spent(70000, fixed: 70000), 5000),
        'No daily spending. Fixed bills of RM700.00 are not counted.',
      );
    });

    test('a salary day says so', () {
      expect(dayVerdict(spent(9000, salary: true), 5000), 'Salary day.');
    });
  });

  group('all transactions filter', () {
    SavedTx row(int id, String desc, Direction dir, {String bank = ''}) =>
        SavedTx(
          id: id,
          bank: bank,
          source: TxSource.hand,
          tx: Tx(
            date: day(2026, 12, id),
            description: desc,
            sen: 100,
            dir: dir,
            category: categorize(desc, dir),
          ),
        );
    final all = [
      row(1, 'GrabFood', Direction.moneyOut, bank: 'TNG eWallet'),
      row(2, 'Gaji Disember', Direction.moneyIn, bank: 'Maybank'),
      row(3, 'Shopee', Direction.moneyOut, bank: 'Maybank'),
    ];
    List<int> ids(String q, TxFilter f) => [
      for (final s in filterTxs(all, q, f)) s.id,
    ];

    test('newest first', () {
      expect(ids('', TxFilter.all), [3, 2, 1]);
    });

    test('money in or out', () {
      expect(ids('', TxFilter.moneyIn), [2]);
      expect(ids('', TxFilter.moneyOut), [3, 1]);
    });

    test('search covers description, category and bank, any case', () {
      expect(ids('maybank', TxFilter.all), [3, 2]);
      expect(ids('FOOD', TxFilter.all), [1]); // "Food & drinks"
      expect(ids('  shopee ', TxFilter.all), [3]);
      expect(ids('maybank', TxFilter.moneyOut), [3]);
      expect(ids('nothing like this', TxFilter.all), isEmpty);
    });
  });
}
