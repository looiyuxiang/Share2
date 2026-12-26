import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:share2_money/money/split_bill.dart';

Map<String, int> amounts(BillSplit s) => {
  for (final p in s.shares) p.personId: p.sen,
};

/// Checks the rule from decision A (17 Dec): shares add up to the bill, the
/// payer pays their exact share rounded down, everyone else is within 1 sen
/// of exact, and every working adds up.
void expectFair(BillSplit s, String payer, Map<String, Rational> exact) {
  expect(s.sharesTotal, s.billTotal, reason: 'shares must add up to the bill');
  for (final p in s.shares) {
    final e = exact[p.personId]!;
    final lineSum = p.lines.fold(0, (a, l) => a + l.sen);
    expect(lineSum, p.sen, reason: 'working must add up for ${p.personId}');
    expect(p.sen, greaterThanOrEqualTo(0));
    if (p.personId == payer) {
      expect(p.sen, e.floor(), reason: 'payer pays exact rounded down');
    } else {
      expect(
        p.sen == e.floor() || p.sen == e.ceil(),
        isTrue,
        reason: '${p.personId} within 1 sen of exact',
      );
    }
  }
}

/// A fraction of sen, for checking.
class Rational {
  Rational(this.n, this.d);
  final BigInt n;
  final BigInt d;
  int floor() => (n ~/ d).toInt();
  int ceil() => ((n + d - BigInt.one) ~/ d).toInt();
}

void main() {
  group('matches the HTML when there is no rounding to fix', () {
    // split.html split() in Node: a 1183, b 784, c 1183, teh jug 334 to b
    // (first to tap gets the left-over sen).
    final s = splitBill(
      people: ['a', 'b', 'c'],
      payerId: 'a',
      items: const [
        BillItem(
          name: 'Teh jug',
          priceSen: 1000,
          shared: true,
          taps: ['b', 'a', 'c'],
        ),
        BillItem(name: 'Nasi lemak', priceSen: 850, qty: 2, taps: ['a', 'c']),
        BillItem(name: 'Roti', priceSen: 150, qty: 3, taps: ['b', 'b', 'b']),
      ],
    );

    test('shares', () {
      expect(amounts(s), {'a': 1183, 'b': 784, 'c': 1183});
      expect(s.sharesTotal, 3150);
      expect(s.complete, isTrue);
    });

    test('working shows each item', () {
      final b = s.shares.firstWhere((p) => p.personId == 'b');
      expect(b.lines.map((l) => l.toString()), [
        'Teh jug (RM10.00 shared ÷ 3): RM3.34',
        'Roti: 3 × RM1.50: RM4.50',
      ]);
      final c = s.shares.firstWhere((p) => p.personId == 'c');
      // c's exact share is RM11.83⅓; shown food adds to RM11.83.
      expect(c.lines.map((l) => l.sen), [333, 850]);
    });
  });

  group('payer never loses (decision A)', () {
    // In the HTML, service charge and SST rounded per person left the payer
    // 2 sen short on this bill: shares 3502 + 3186 + 2870 + 2555 = RM121.13
    // against a bill of RM121.15 (found by running split.html in Node, which
    // also charged SST on the service charge; the bill is RM120.52 here).
    const prices = [3004, 2733, 2462, 2191];
    final items = [
      for (var i = 0; i < 4; i++)
        BillItem(name: 'Item $i', priceSen: prices[i], taps: ['p$i']),
    ];
    final s = splitBill(
      people: ['p0', 'p1', 'p2', 'p3'],
      payerId: 'p0',
      items: items,
      charges: const BillCharges.rates(serviceBp: 1000, sstBp: 600),
    );

    test('charges are worked out once for the whole bill', () {
      expect(s.food, 10390);
      expect(s.service, 1039);
      expect(s.sst, 623); // 6% of RM103.90 food = RM6.234, not of the service
      expect(s.billTotal, 12052);
      expect(
        s.working,
        'Bill RM120.52 = food RM103.90 + service charge RM10.39 + SST RM6.23',
      );
    });

    test('shares add up to the bill and the payer pays exact rounded down', () {
      final f = BigInt.from(10390), bill = BigInt.from(12052);
      expectFair(s, 'p0', {
        for (var i = 0; i < 4; i++)
          'p$i': Rational(BigInt.from(prices[i]) * bill, f),
      });
      // exact: 3484.53, 3170.17, 2855.82, 2541.48
      expect(amounts(s), {'p0': 3484, 'p1': 3170, 'p2': 2856, 'p3': 2542});
    });

    test('working shows the charge share and the rounding', () {
      final p1 = s.shares[1];
      expect(p1.lines.map((l) => l.toString()), [
        'Item 1: 1 × RM27.33: RM27.33',
        'Service charge + SST: RM27.33 ÷ RM103.90 food × RM16.62: RM4.37',
      ]);
      final p0 = s.shares[0];
      expect(p0.lines.last.label, 'Rounding (payer never loses)');
      expect(p0.lines.last.sen, -1);
    });
  });

  test('printed service charge and SST amounts', () {
    final s = splitBill(
      people: ['me', 'ali'],
      payerId: 'ali',
      items: const [
        BillItem(name: 'Mee goreng', priceSen: 1000, taps: ['me']),
        BillItem(name: 'Nasi ayam', priceSen: 2000, taps: ['ali']),
      ],
      charges: const BillCharges.amounts(service: 300, sst: 199),
    );
    expect(s.billTotal, 3499);
    // exact: me 1166.33, ali 2332.67. Payer ali rounds down: 2332.
    expect(amounts(s), {'me': 1167, 'ali': 2332});
    expect(s.sharesTotal, 3499);
  });

  test('untapped food keeps its own part of the charges', () {
    final s = splitBill(
      people: ['a', 'b'],
      payerId: 'a',
      items: const [
        BillItem(name: 'Kopi', priceSen: 500, taps: ['a']),
        BillItem(name: 'Teh', priceSen: 500, qty: 2, taps: ['b']),
        BillItem(name: 'Kuih', priceSen: 300, shared: true),
      ],
      charges: const BillCharges.amounts(service: 130, sst: 0),
    );
    expect(s.complete, isFalse);
    expect(s.untapped.map((u) => '${u.name} ${u.unitsLeft}'), [
      'Teh 1',
      'Kuih 1',
    ]);
    // Food RM18.00, charge RM1.30: a 500 × 1930 ÷ 1800 = 536.1, b the same.
    expect(amounts(s), {'a': 536, 'b': 537});
  });

  test('a payer who ate nothing pays nothing; others cover the bill', () {
    final s = splitBill(
      people: ['host', 'x', 'y'],
      payerId: 'host',
      items: const [
        BillItem(name: 'Satay', priceSen: 1001, shared: true, taps: ['x', 'y']),
      ],
      charges: const BillCharges.rates(sstBp: 600),
    );
    expect(s.billTotal, 1061);
    expect(amounts(s), {'x': 531, 'y': 530});
  });

  test('SST is on the food only, never on the service charge', () {
    // RM100.00 + 10% service RM10.00 + 6% SST RM6.00 = RM116.00.
    const rates = BillCharges.rates(serviceBp: 1000, sstBp: 600);
    expect(rates.forFood(10000), (service: 1000, sst: 600));
    // The service charge makes no difference to the SST.
    expect(const BillCharges.rates(sstBp: 600).forFood(10000).sst, 600);
    // Amounts printed on the receipt are kept as they are.
    const printed = BillCharges.amounts(service: 1000, sst: 660);
    expect(printed.forFood(10000), (service: 1000, sst: 660));
  });

  test('more taps than units is refused', () {
    expect(
      () => splitBill(
        people: ['a'],
        payerId: 'a',
        items: const [
          BillItem(name: 'Kopi', priceSen: 300, taps: ['a', 'a']),
        ],
      ),
      throwsArgumentError,
    );
  });

  test('random bills: always fair to the payer', () {
    final r = Random(17);
    for (var t = 0; t < 500; t++) {
      final people = [for (var i = 0; i < 2 + r.nextInt(5); i++) 'p$i'];
      final payer = people[r.nextInt(people.length)];
      final items = <BillItem>[];
      for (var k = 0; k < 1 + r.nextInt(6); k++) {
        final price = 1 + r.nextInt(3000);
        if (r.nextBool()) {
          final who = (people.toList()..shuffle(r)).take(
            1 + r.nextInt(people.length),
          );
          items.add(
            BillItem(
              name: 's$k',
              priceSen: price,
              shared: true,
              taps: who.toList(),
            ),
          );
        } else {
          final qty = 1 + r.nextInt(3);
          items.add(
            BillItem(
              name: 'i$k',
              priceSen: price,
              qty: qty,
              taps: [
                for (var u = 0; u < qty; u++) people[r.nextInt(people.length)],
              ],
            ),
          );
        }
      }
      final charges = r.nextBool()
          ? BillCharges.rates(
              serviceBp: r.nextInt(2) * 1000,
              sstBp: r.nextInt(2) * 600,
            )
          : BillCharges.amounts(service: r.nextInt(500), sst: r.nextInt(300));
      final s = splitBill(
        people: people,
        payerId: payer,
        items: items,
        charges: charges,
      );

      // Exact food per person, as a fraction over the product of sharer counts.
      var l = BigInt.one;
      for (final it in items.where((i) => i.shared)) {
        l *= BigInt.from(it.taps.length);
      }
      final food = {for (final p in people) p: BigInt.zero};
      for (final it in items) {
        if (it.shared) {
          for (final p in it.taps) {
            food[p] =
                food[p]! +
                BigInt.from(it.totalSen) * l ~/ BigInt.from(it.taps.length);
          }
        } else {
          for (final p in it.taps) {
            food[p] = food[p]! + BigInt.from(it.priceSen) * l;
          }
        }
      }
      final f = BigInt.from(s.food), bill = BigInt.from(s.billTotal);
      expectFair(s, payer, {
        for (final p in people) p: Rational(food[p]! * bill, l * f),
      });
    }
  });

  group('friends owe you / you owe (bug 4)', () {
    test('you paid: unpaid shares of others are owed to you', () {
      final o = owedSummary(const [
        SavedBill(
          payerId: 'me',
          meId: 'me',
          shares: [
            SavedShare('me', 1000),
            SavedShare('a', 1200),
            SavedShare('b', 800, paid: true),
          ],
        ),
      ]);
      expect(o.owedToYou, 1200);
      expect(o.peopleOweYou, 1);
      expect(o.youOwe, 0);
    });

    test(
      'a friend paid: your unpaid share is what you owe, not owed to you',
      () {
        // The HTML counted the 1000 (and Ali's 500) as "friends owe you".
        final o = owedSummary(const [
          SavedBill(
            payerId: 'f',
            meId: 'me',
            shares: [
              SavedShare('f', 2000),
              SavedShare('me', 1000),
              SavedShare('ali', 500),
            ],
          ),
        ]);
        expect(o.owedToYou, 0);
        expect(o.youOwe, 1000);
        expect(o.billsYouOwe, 1);
      },
    );
  });

  group('free food with a service charge', () {
    // Air kosong is RM0.00 but the shop still adds RM5.00 service charge.
    // There is no "how much each ate", so the people who tapped share it
    // equally. This used to divide by zero and crash the bill screen.
    test('shares the charge equally, payer never loses', () {
      final s = splitBill(
        people: ['me', 'ali', 'abu'],
        payerId: 'me',
        items: const [
          BillItem(
            name: 'Air kosong',
            priceSen: 0,
            qty: 3,
            taps: ['me', 'ali', 'abu'],
          ),
        ],
        charges: const BillCharges.amounts(service: 500, sst: 0),
      );
      expect(s.billTotal, 500);
      // 500 ÷ 3 = 166.67: payer rounds down, the other two share the rest.
      expect(amounts(s), {'me': 166, 'ali': 167, 'abu': 167});
      expectFair(s, 'me', {
        for (final p in ['me', 'ali', 'abu'])
          p: Rational(BigInt.from(500), BigInt.from(3)),
      });
      expect(
        s.shares.first.lines.map((l) => l.label),
        contains('Service charge: RM5.00 ÷ 3 people'),
      );
      expect(s.complete, isTrue);
    });

    test('nobody tapped: nothing to save, and no crash', () {
      final s = splitBill(
        people: ['me', 'ali'],
        payerId: 'me',
        items: const [BillItem(name: 'Air kosong', priceSen: 0)],
        charges: const BillCharges.amounts(service: 500, sst: 0),
      );
      expect(s.shares, isEmpty);
      expect(s.complete, isFalse); // shares (RM0.00) don't add up to RM5.00
    });
  });

  test('one item shared by 3: the odd sen is on friends, no rounding line', () {
    final s = splitBill(
      people: ['me', 'ali', 'siti'],
      payerId: 'me',
      items: const [
        BillItem(
          name: 'Jug',
          priceSen: 2000,
          shared: true,
          taps: ['me', 'ali', 'siti'],
        ),
      ],
    );
    // RM20.00 ÷ 3 = RM6.66⅔: friends RM6.67 each, the payer RM6.66.
    expect(
      {for (final p in s.shares) p.personId: p.sen},
      {'me': 666, 'ali': 667, 'siti': 667},
    );
    expect(s.shares.every((p) => p.lines.length == 1 && !p.rounded), isTrue);
    expect(s.payerLast.map((p) => p.personId), ['ali', 'siti', 'me']);
  });
}
