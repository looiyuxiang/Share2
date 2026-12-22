import 'package:flutter_test/flutter_test.dart';
import 'package:share2_money/money/categories.dart';
import 'package:share2_money/money/dates.dart';
import 'package:share2_money/money/spending.dart';

void main() {
  group('categories match the HTML catOf on ordinary descriptions', () {
    const out = Direction.moneyOut, inn = Direction.moneyIn;
    // Expected values from the HTML catOf() run in Node, except the fixes
    // marked below.
    final cases = {
      ('GRAB FOOD 123', out): Category.food,
      ('GRAB*RIDE KL', out): Category.transport,
      ('PETRONAS JALAN AMPANG', out): Category.transport,
      ('NETFLIX.COM', out): Category.fun,
      ('TNB BILL', out): Category.bills,
      ('SEWA RUMAH DIS', out): Category.rent,
      ('MR DIY TAMAN U', out): Category.shopping,
      ('DUITNOW TRF ALI', out): Category.transfers,
      ('RANDOM SHOP', out): Category.others,
      ('Disney Plus', out): Category.fun,
      ('GAJI NOV', inn): Category.income,
      ('RELOAD TNG', inn): Category.topUp,
      ('DUITNOW TRF FROM ALI', inn): Category.transfers,
      // Matches no rule: Others, not Income (no green salary day).
      ('PAYMENT FROM X', inn): Category.others,
      // Phone credit is a bill; a TNG reload is still a top-up.
      ('HOTLINK RELOAD', out): Category.bills,
      ('DIGI PREPAID TOP UP', out): Category.bills,
      ('MAXIS TOPUP 0123', out): Category.bills,
      ('RELOAD CELCOM XPAX', out): Category.bills,
      ('TNG EWALLET RELOAD', out): Category.topUp,
      ('TOP UP GRABPAY', out): Category.topUp,
      // AEON Credit is a loan payment; AEON the shop is groceries.
      ('AEON CREDIT SERVICE', out): Category.bills,
      ('AEON BIG MID VALLEY', out): Category.groceries,
    };
    cases.forEach((k, v) {
      test('${k.$1} → ${v.label}', () => expect(categorize(k.$1, k.$2), v));
    });
  });

  group('whole words only (bug 8)', () {
    const out = Direction.moneyOut;
    test('DISNEY PLUS SUBSCRIPTION is fun, not the PLUS highway', () {
      // HTML: Transport.
      expect(categorize('DISNEY PLUS SUBSCRIPTION', out), Category.fun);
    });
    test('PLUS highway is still transport', () {
      expect(categorize('PLUS MALAYSIA BERHAD', out), Category.transport);
    });
    test('"current account" is not rent', () {
      // HTML: Rent & home ("rent" inside "current").
      expect(categorize('current account fee', out), Category.others);
    });
    test('DigitalOcean is not Digi', () {
      // HTML: Bills.
      expect(categorize('DigitalOcean', out), Category.others);
      expect(categorize('DIGI POSTPAID', out), Category.bills);
    });
    test('other words that used to match inside words', () {
      expect(
        categorize('SHELLOUT TRADING', out),
        Category.others,
      ); // not "shell"
      expect(categorize('PARENT CLUB', out), Category.others); // not "rent"
      expect(categorize('YESTERDAY STORE', out), Category.others); // not "yes"
    });
  });

  group('business or personal guess (matches HTML suggest)', () {
    const inn = Direction.moneyIn, out = Direction.moneyOut;
    final cases = {
      ('DuitNow QR payment received', 500, inn): Guess.business,
      ('Transfer from Mak', 25000, inn): Guess.personal,
      ('Reload', 3000, inn): Guess.personal,
      ('From Ali', 3000, inn): Guess.business,
      ('Borong Ais Sdn Bhd', 3000, out): Guess.business,
      ('Netflix', 5500, out): Guess.personal,
      ('Kedai X', 1000, out): Guess.unsure,
    };
    cases.forEach((k, v) {
      test(
        '${k.$1} → ${v.name}',
        () => expect(guessBusiness(k.$1, k.$3, k.$2).guess, v),
      );
    });

    test('"service tax" is not ice (bug 8)', () {
      // HTML: business, because "ice" is inside "service".
      expect(guessBusiness('service tax', out, 600).guess, Guess.unsure);
    });

    test('plurals of supplies still match', () {
      expect(guessBusiness('CUPS AND LIDS', out, 3000).guess, Guess.business);
    });

    test('a reason is always given', () {
      expect(
        guessBusiness('Kedai X', out, 1000).reason,
        'Not sure, please decide',
      );
    });
  });

  test('money in that matches no rule never makes a green salary day', () {
    const inn = Direction.moneyIn;
    Tx row(String desc) => Tx(
      date: day(2026, 12, 1),
      description: desc,
      sen: 100000, // RM1,000.00, above the RM500.00 salary threshold
      dir: inn,
      category: categorize(desc, inn),
    );
    DayColour colourOf(Tx t) =>
        dayColour(dayMoney([t])[day(2026, 12, 1)], 5000);
    expect(colourOf(row('PAYMENT FROM X')), isNot(DayColour.salary));
    expect(colourOf(row('GAJI DISEMBER')), DayColour.salary);
  });

  test('which statement rows are also stall QR payments', () {
    const inn = Direction.moneyIn, out = Direction.moneyOut;
    expect(isStallQrRow('DUITNOW QR RECEIVE FROM ALI', inn), isTrue);
    expect(isStallQrRow('Payment received', inn), isTrue);
    expect(isStallQrRow('PASAR BORONG SUSU SEGAR', out), isTrue); // supplier
    // Your own money stays personal, so "to check" isn't flooded.
    expect(isStallQrRow('GRABFOOD', out), isFalse);
    expect(isStallQrRow('SALARY ABC', inn), isFalse);
    expect(isStallQrRow('QR RELOAD REFUND', inn), isFalse);
  });

  test(
    'categories to pick: money out is never income, money in never food',
    () {
      final out = categoriesFor(Direction.moneyOut);
      expect(out, isNot(contains(Category.income)));
      expect(out, isNot(contains(Category.topUp)));
      expect(out, containsAll([Category.food, Category.rent, Category.others]));
      expect(categoriesFor(Direction.moneyIn), [
        Category.income,
        Category.transfers,
        Category.others,
      ]);
      // A statement row can be a top-up.
      expect(
        categoriesFor(Direction.moneyOut, topUp: true),
        contains(Category.topUp),
      );
    },
  );
}
