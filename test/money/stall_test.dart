import 'package:flutter_test/flutter_test.dart';
import 'package:share2_money/money/dates.dart';
import 'package:share2_money/money/stall.dart';

void main() {
  group('one night, one stall (matches HTML dayCalc)', () {
    // HTML: cash 30250, sales 32750, costs 5700, profit 27050.
    const entry = StallEntry(
      placeId: 'L1',
      floatStart: 5000,
      floatEnd: 32050,
      sold: 40,
      fee: 1500,
      cashForSupplies: 1200,
      cashTaken: 2000,
    );
    final n = calcNight(
      date: day(2026, 11, 3),
      stalls: [entry],
      qrIn: 2500, // business QR in only: 1250 + 800 + 450
      qrOut: 3000,
    );

    test('numbers', () {
      expect(n.cashSales, 30250);
      expect(n.sales, 32750);
      expect(n.costs, 5700);
      expect(n.profit, 27050);
      expect(n.selling, isTrue);
      expect(n.stalls.single.profit, 27050);
    });

    test('working', () {
      expect(
        entry.cashWorking,
        'Cash sales RM302.50 = box at the end RM320.50 − starting cash RM50.00 '
        '+ paid from the box RM12.00 + taken for yourself RM20.00',
      );
      expect(
        n.working,
        'Profit RM270.50 = cash RM302.50 + QR RM25.00 − costs RM57.00',
      );
      expect(
        n.costsWorking,
        'Costs RM57.00 = stall fee RM15.00 + paid from the box RM12.00 '
        '+ paid by QR RM30.00 + stock RM0.00',
      );
    });

    test('rugi night', () {
      final r = calcNight(
        date: day(2026, 11, 4),
        stalls: const [StallEntry(floatStart: 5000, floatEnd: 6000, fee: 2500)],
      );
      expect(r.profit, -1500);
      expect(
        r.working,
        'Loss RM15.00 = cash RM10.00 + QR RM0.00 − costs RM25.00',
      );
    });

    test('not packed up yet: no cash sales', () {
      const open = StallEntry(floatStart: 5000, fee: 1500);
      expect(open.cashSales, 0);
      expect(open.cashWorking, 'Not packed up yet');
    });
  });

  group('stall fee from the box and cost of goods', () {
    // A food seller: box 100.00, sold 268.00 cash and 145.00 QR. From the box:
    // fee 15.00, ice and helper 52.00, so 301.00 is left. Chicken and rice
    // 182.00, paid that morning from her purse.
    StallEntry kakYah({int supplies = 5200}) => StallEntry(
      floatStart: 10000,
      floatEnd: 30100,
      fee: 1500,
      feeFromBox: true,
      cashForSupplies: supplies,
      goodsCost: 18200,
    );

    test('the fee is taken off once, and the goods are a cost', () {
      final n = calcNight(
        date: day(2026, 12, 15),
        stalls: [kakYah()],
        qrIn: 14500,
      );
      expect(n.cashSales, 26800);
      expect(n.sales, 41300);
      expect(n.costs, 1500 + 5200 + 18200);
      expect(n.profit, 16400);
      expect(n.stalls.single.profit, 16400);
      expect(
        n.stalls.single.entry.cashWorking,
        'Cash sales RM268.00 = box at the end RM301.00 − starting cash '
        'RM100.00 + paid from the box RM52.00 + taken for yourself RM0.00 '
        '+ stall fee from the box RM15.00',
      );
      expect(
        n.costsWorking,
        'Costs RM249.00 = stall fee RM15.00 + paid from the box RM52.00 '
        '+ paid by QR RM0.00 + stock RM0.00 + cost of goods RM182.00',
      );
    });

    test('a fee paid another way does not change the cash sales', () {
      const e = StallEntry(floatStart: 6000, floatEnd: 13400, fee: 1200);
      expect(e.cashSales, 7400);
      expect(e.cashWorking, isNot(contains('fee')));
      final n = calcNight(date: day(2026, 12, 16), stalls: const [e]);
      expect(n.profit, 6200);
    });

    test('not packed up yet: a ticked fee is not a sale', () {
      const e = StallEntry(floatStart: 10000, fee: 1500, feeFromBox: true);
      expect(e.cashSales, 0);
    });

    test('two stalls: each has its own fee, goods and profit', () {
      final n = calcNight(
        date: day(2026, 12, 20),
        stalls: [
          kakYah(),
          const StallEntry(
            floatStart: 5000,
            floatEnd: 15000,
            fee: 1000,
            goodsCost: 4000,
          ),
        ],
      );
      // 268.00 − 249.00, and 100.00 − 50.00
      expect(n.stalls.map((s) => s.profit), [1900, 5000]);
      expect(n.goodsCost, 22200);
      expect(n.profit, 6900);
    });

    test('the month: goods have their own line, the parts add up', () {
      final m = stallMonth([
        calcNight(date: day(2026, 12, 15), stalls: [kakYah()], qrIn: 14500),
        calcNight(
          date: day(2026, 12, 17),
          stalls: [kakYah(supplies: 1000)],
          qrOut: 700,
        ),
      ]);
      expect(m.goodsCost, 36400);
      expect(m.fees, 3000);
      expect(m.otherCosts, 5200 + 1000 + 700);
      expect(m.goodsCost + m.fees + m.stock + m.otherCosts, m.costs);
    });
  });

  group('two stalls in one night (matches HTML dayCalc)', () {
    List<StallEntry> stalls({required int soldB}) => [
      const StallEntry(
        placeId: 'L1',
        floatStart: 5000,
        floatEnd: 25000,
        sold: 30,
        fee: 1500,
        cashForSupplies: 500,
      ),
      StallEntry(
        placeId: 'L2',
        floatStart: 3000,
        floatEnd: 15000,
        sold: soldB,
        fee: 2000,
      ),
    ];

    test('split by number sold when every stall entered it', () {
      final n = calcNight(
        date: day(2026, 11, 4),
        stalls: stalls(soldB: 20),
        qrIn: 10001,
        qrOut: 777,
      );
      expect(n.splitBy, SplitBy.sold);
      expect(n.stalls.map((s) => s.qrIn), [6001, 4000]);
      expect(n.stalls.map((s) => s.sharedCosts), [466, 311]);
      expect(n.stalls.map((s) => s.profit), [24035, 13689]);
      expect(n.profit, 37724);
    });

    test('split by cash sales when one has no number sold', () {
      final n = calcNight(
        date: day(2026, 11, 4),
        stalls: stalls(soldB: 0),
        qrIn: 10001,
        qrOut: 777,
      );
      expect(n.splitBy, SplitBy.cashSales);
      expect(n.stalls.map((s) => s.qrIn), [6308, 3693]);
      expect(n.stalls.map((s) => s.sharedCosts), [490, 287]);
      expect(n.stalls.map((s) => s.profit), [24318, 13406]);
      expect(n.profit, 37724);
    });

    test('stall profits always add up to the night', () {
      final n = calcNight(
        date: day(2026, 11, 4),
        stalls: const [
          StallEntry(floatStart: 0, floatEnd: 100, sold: 1),
          StallEntry(floatStart: 0, floatEnd: 100, sold: 1),
          StallEntry(floatStart: 0, floatEnd: 100, sold: 1),
        ],
        qrIn: 2,
        qrOut: 1,
      );
      expect(n.stalls.map((s) => s.qrIn), [1, 1, 0]); // never −1
      expect(n.stalls.fold(0, (a, s) => a + s.profit), n.profit);
    });
  });

  group('stock spread (bug 7)', () {
    final nights = [
      day(2026, 11, 1),
      day(2026, 11, 3),
      day(2026, 11, 5),
      day(2026, 11, 6),
      day(2026, 11, 7),
    ];
    final spread = spreadStock([
      StockBuy(
        id: 's1',
        name: 'Matcha',
        date: day(2026, 11, 1),
        cost: 10000,
        nights: 3,
      ),
      StockBuy(
        id: 's2',
        name: 'Straws',
        date: day(2026, 11, 3),
        cost: 2,
        nights: 4,
      ),
    ], nights);

    Map<String, List<String>> show() => {
      for (final n in nights)
        '${n.month}-${n.day}': [
          for (final c in spread.on(n)) '${c.name}:${c.sen}',
        ],
    };

    test('charged to the next selling nights from the day bought', () {
      // HTML: Matcha 3333, 3333, 3334 and Straws 1, 1, 1, −1.
      // Now: the extra sen goes first and nothing goes below zero.
      expect(show(), {
        '11-1': ['Matcha:3334'],
        '11-3': ['Matcha:3333', 'Straws:1'],
        '11-5': ['Matcha:3333', 'Straws:1'],
        '11-6': ['Straws:0'],
        '11-7': ['Straws:0'],
      });
      expect(spread.nightsUsed, {'s1': 3, 's2': 4});
    });

    test('used part way: only nights so far are charged', () {
      final s = spreadStock([
        StockBuy(
          id: 'x',
          name: 'Cups',
          date: day(2026, 11, 5),
          cost: 900,
          nights: 4,
        ),
      ], nights);
      expect(s.nightsUsed['x'], 3);
      expect(
        [for (final n in nights) s.on(n).fold(0, (a, c) => a + c.sen)],
        [0, 0, 225, 225, 225],
      );
    });

    test('stock charge goes into the night', () {
      final n = calcNight(
        date: day(2026, 11, 1),
        stalls: const [StallEntry(floatStart: 0, floatEnd: 20000)],
        stock: spread.on(day(2026, 11, 1)),
      );
      expect(n.stockSen, 3334);
      expect(n.profit, 20000 - 3334);
      expect(
        spread.on(day(2026, 11, 1)).single.working,
        'Matcha: RM100.00 ÷ 3 nights',
      );
    });
  });

  group('rest days and late nights', () {
    test('a cost paid on a rest day still counts (bug 2)', () {
      // HTML bizRange: n 1, costs 1000, profit 9000: the RM30.00 ice vanished.
      final m = stallMonth([
        calcNight(
          date: day(2026, 11, 9),
          stalls: const [
            StallEntry(floatStart: 5000, floatEnd: 15000, fee: 1000),
          ],
        ),
        calcNight(date: day(2026, 11, 10), qrOut: 3000),
      ]);
      expect(m.nights, 1);
      expect(m.costs, 4000);
      expect(m.profit, 6000);
      expect(m.days.length, 2);
      expect(m.days.last.profit, -3000);
    });

    test(
      'a night marked resting ignores its stalls but keeps costs (bug 5)',
      () {
        const stalls = [StallEntry(floatStart: 0, floatEnd: 9000, fee: 1000)];
        final n = calcNight(
          date: day(2026, 11, 2),
          stalls: stalls,
          qrOut: 500,
          resting: true,
        );
        expect(n.stalls, isEmpty);
        expect(n.selling, isFalse);
        expect(n.counts, isTrue);
        expect(n.profit, -500);
        expect(stalls, hasLength(1)); // the records themselves are untouched
      },
    );

    test('QR after midnight belongs to the night before (bug 1)', () {
      expect(nightDateFor(DateTime(2026, 11, 4, 0, 30)), day(2026, 11, 3));
      expect(nightDateFor(DateTime(2026, 11, 4, 3, 59)), day(2026, 11, 3));
      expect(nightDateFor(DateTime(2026, 11, 4, 4, 0)), day(2026, 11, 4));
      expect(nightDateFor(DateTime(2026, 11, 4, 19, 15)), day(2026, 11, 4));
      expect(nightDateFor(DateTime(2026, 1, 1, 1)), day(2025, 12, 31));
    });
  });

  group('month conclusion', () {
    final m = stallMonth([
      calcNight(
        date: day(2026, 11, 3),
        stalls: const [
          StallEntry(
            placeId: 'L1',
            floatStart: 0,
            floatEnd: 12000,
            sold: 30,
            fee: 1500,
          ),
        ],
        qrIn: 3000,
      ),
      calcNight(
        date: day(2026, 11, 5),
        stalls: const [
          StallEntry(
            placeId: 'L2',
            floatStart: 0,
            floatEnd: 2000,
            sold: 5,
            fee: 2500,
          ),
        ],
      ),
      calcNight(
        date: day(2026, 11, 6),
        stalls: const [
          StallEntry(
            placeId: 'L1',
            floatStart: 0,
            floatEnd: 9001,
            sold: 20,
            fee: 1500,
          ),
        ],
      ),
      calcNight(date: day(2026, 11, 7)), // nothing happened: left out
    ]);

    test('totals and working', () {
      expect(m.nights, 3);
      expect(m.sales, 26001);
      expect(m.costs, 5500);
      expect(m.profit, 20501);
      expect(m.profitWorking, '= sales RM260.01 − costs RM55.00');
      expect(m.perNight, 6834); // 6833.67
      expect(m.perNightWorking, '= RM205.01 ÷ 3 nights (2 profit, 1 loss)');
      expect(m.best!.date, day(2026, 11, 3));
      expect(m.worst!.date, day(2026, 11, 5));
    });

    test('per item on one night (the 22 Dec test night)', () {
      final n = calcNight(
        date: day(2026, 12, 22),
        qrIn: 840,
        qrOut: 500,
        stalls: const [
          StallEntry(
            floatStart: 5000,
            floatEnd: 18650,
            sold: 30,
            fee: 1500,
            cashForSupplies: 620,
            cashTaken: 500,
          ),
        ],
      );
      expect(n.perItem!.price, 520); // 15610 ÷ 30 = 520.33
      expect(n.perItem!.cost, 87); // 2620 ÷ 30 = 87.33
      expect(n.perItem!.profit, 433); // 12990 ÷ 30
      expect(n.perItemWorking, 'Each = night total ÷ 30 sold');
    });

    test('per item on a rugi night is below zero', () {
      final n = calcNight(
        date: day(2026, 12, 22),
        stalls: const [
          StallEntry(floatStart: 0, floatEnd: 1000, sold: 10, fee: 1500),
        ],
      );
      expect(n.perItem!.profit, -50);
    });

    test('no per item for the night unless every stall entered it', () {
      final n = calcNight(
        date: day(2026, 12, 22),
        stalls: const [
          StallEntry(floatStart: 0, floatEnd: 10000, sold: 20),
          StallEntry(floatStart: 0, floatEnd: 5000),
        ],
      );
      expect(n.perItem, isNull);
      expect(n.stalls[0].perItem!.price, 500);
      expect(n.stalls[1].perItem, isNull);
      expect(calcNight(date: day(2026, 12, 22)).perItem, isNull);
    });

    test('per item sold', () {
      expect(m.sold, 55);
      expect(m.perItem!.price, 473); // 26001 ÷ 55 = 472.75
      expect(m.perItem!.cost, 100);
      expect(m.perItem!.profit, 373); // 372.75
      expect(m.perItemWorking, 'Each = month total ÷ 55 sold');
    });

    test('rugi month rounds per night like the HTML (halves toward +)', () {
      final r = stallMonth([
        calcNight(
          date: day(2026, 11, 1),
          stalls: const [StallEntry(floatStart: 0, floatEnd: 0, fee: 3)],
        ),
        calcNight(
          date: day(2026, 11, 2),
          stalls: const [StallEntry(floatStart: 0, floatEnd: 0, fee: 2)],
        ),
      ]);
      expect(r.profit, -5);
      expect(r.perNight, -2); // Math.round(−2.5) = −2
    });
  });

  test('best spots: average profit a night', () {
    // HTML spotRank on the same nights: L2 avg 1000, L1 avg −125.
    final ranks = rankSpots([
      calcNight(
        date: day(2026, 11, 11),
        stalls: const [
          StallEntry(placeId: 'L1', floatStart: 5000, floatEnd: 5000, fee: 250),
        ],
      ),
      calcNight(
        date: day(2026, 11, 12),
        stalls: const [
          StallEntry(placeId: 'L1', floatStart: 5000, floatEnd: 5000),
        ],
      ),
      calcNight(
        date: day(2026, 11, 13),
        stalls: const [
          StallEntry(placeId: 'L2', floatStart: 0, floatEnd: 1000),
        ],
      ),
    ]);
    expect(
      [
        for (final r in ranks)
          '${r.placeId} ${r.nights} ${r.profit} ${r.average}',
      ],
      ['L2 1 1000 1000', 'L1 2 -250 -125'],
    );
    expect(ranks.last.working, '−RM2.50 ÷ 2 nights');
  });

  group('trend: facts only, no advice', () {
    final today = day(2026, 12, 17);
    NightResult sale(DateTime d, int sen) => calcNight(
      date: d,
      stalls: [StallEntry(floatStart: 0, floatEnd: sen)],
    );

    test('last 28 days against the 28 before', () {
      final t = salesTrend([
        sale(today, 100000), // in the recent 28 days (today counts)
        sale(addDays(today, -27), 140000), // first day of the recent 28
        sale(addDays(today, -28), 200000), // last day of the 28 before
        sale(addDays(today, -55), 3400), // first day of the 28 before
        sale(addDays(today, -56), 99999), // too old
        sale(addDays(today, 1), 99999), // future
      ], today);
      expect(t.recent, 240000);
      expect(t.before, 203400);
      expect(t.percent, 18);
      expect(
        t.working,
        'Sales up 18% on the 4 weeks before: (RM2,400.00 − RM2,034.00) ÷ RM2,034.00',
      );
    });

    test('down, and nothing to compare', () {
      final down = salesTrend([
        sale(today, 500),
        sale(addDays(today, -30), 1000),
      ], today);
      expect(
        down.working,
        'Sales down 50% on the 4 weeks before: (RM5.00 − RM10.00) ÷ RM10.00',
      );
      expect(salesTrend([sale(today, 500)], today).working, isNull);
    });

    test('never promises earnings', () {
      final t = salesTrend([
        sale(today, 500),
        sale(addDays(today, -30), 100),
      ], today);
      expect(
        t.working!.toLowerCase(),
        isNot(matches(RegExp('bring|try|more stock|grow|promo|earn'))),
      );
    });
  });

  group('QR money in: one total, or single payments', () {
    test('only one of them: that one, nothing to explain', () {
      const total = NightQr(total: 8400);
      const payments = NightQr(payments: 2400, count: 3);
      expect((total.sen, total.working), (8400, null));
      expect((payments.sen, payments.working), (2400, null));
      expect(const NightQr().sen, 0);
    });
    test('both: never added together, the bigger one counts', () {
      const inside = NightQr(total: 8400, payments: 800, count: 1);
      expect(inside.sen, 8400); // not 9200
      expect(
        inside.working,
        'QR RM84.00 = the total you typed. The 1 payment below (RM8.00) is '
        'already in it, so not added again.',
      );
      const more = NightQr(total: 8400, payments: 9000, count: 12);
      expect(more.sen, 9000); // not 17400
      expect(
        more.working,
        'QR RM90.00 = the 12 payments below. That is more than the total you '
        'typed (RM84.00), so your total is not used.',
      );
      const same = NightQr(total: 8400, payments: 8400, count: 9);
      expect((same.sen, same.usesTotal), (8400, true));
    });
  });
}
