import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/features/split/bill_draft.dart';
import 'package:share2_money/features/split/share_sheet.dart';
import 'package:share2_money/import/receipt_parser.dart';

void main() {
  BillDraft withItems() => BillDraft.fresh('Xiang')
      .addItem(name: 'Kopi', priceSen: 300, qty: 2)
      .addItem(name: 'Satay', priceSen: 1000, shared: true)
      .addPerson('Ali'); // Ali is now tapping

  String ali(BillDraft d) =>
      d.people.firstWhere((p) => p.name.startsWith('Ali')).id;

  String id(BillDraft d, String name) =>
      d.items.firstWhere((i) => i.name == name).id;

  test('a new bill has you, as payer and tapper', () {
    final d = BillDraft.fresh('');
    expect(d.people.single.name, 'Me');
    expect(d.people.single.isMe, isTrue);
    expect(d.payerId, meId);
    expect(BillDraft.fresh(' Xiang ').people.single.name, 'Xiang');
  });

  group('one dot per unit', () {
    test('a normal item takes one unit a tap, never more than it has', () {
      var d = withItems();
      final kopi = id(d, 'Kopi');
      d = d.tap(kopi).tap(kopi).tap(kopi);
      expect(d.items.first.taps, [ali(d), ali(d)]);
      expect(d.items.first.full, isTrue);
    });

    test('a shared dish adds each person once', () {
      var d = withItems();
      final satay = id(d, 'Satay');
      d = d.tap(satay);
      expect(d.items[1].shared, isFalse); // only Ali so far
      d = d.copyWith(tapperId: meId).tap(satay);
      expect(d.items[1].taps, [ali(d), meId]);
      expect(d.items[1].shared, isTrue);
      expect(d.items[1].full, isFalse); // others can still join
      // Tapped again: off.
      d = d.tap(satay);
      expect(d.items[1].taps, [ali(d)]);
      expect(d.tap(satay).copyWith(tapperId: ali(d)).tap(satay).items[1].taps, [
        meId,
      ]);
    });

    test('2 of an item: taps count units and never turn it into sharing', () {
      var d = withItems();
      final kopi = id(d, 'Kopi');
      d = d.tap(kopi).copyWith(tapperId: meId).tap(kopi);
      expect(d.items.first.shared, isFalse);
      expect(d.tapsLeft, 1); // the satay
      expect(d.tap(kopi).items.first.taps, [ali(d), meId]); // none left
    });

    test('everyone: shared by all, and tapped again by nobody', () {
      var d = withItems().copyWith(tapperId: everyoneId);
      final kopi = id(d, 'Kopi');
      expect(d.tapsLeft, 3); // 2 kopi + 1 satay
      d = d.tap(kopi);
      expect(d.items.first.shared, isTrue);
      expect(d.items.first.taps, [meId, ali(d)]);
      expect(d.tapsLeft, 1);
      d = d.tap(kopi);
      expect(d.items.first.shared, isFalse);
      expect(d.items.first.taps, isEmpty);
    });

    test('one leaves a shared item of 1: it is theirs alone again', () {
      var d = withItems();
      final satay = id(d, 'Satay');
      d = d.copyWith(tapperId: everyoneId).tap(satay);
      final a = ali(d);
      d = d.removePerson(a);
      expect(d.tapperId, meId); // nobody left to share with
      expect(d.items[1].shared, isFalse);
      expect(d.items[1].taps, [meId]);
    });

    test('take one off removes only your latest dot', () {
      var d = withItems();
      final kopi = id(d, 'Kopi');
      d = d.tap(kopi).copyWith(tapperId: meId).tap(kopi);
      d = d.untap(kopi);
      expect(d.items.first.taps, [ali(d)]);
      expect(d.untap(kopi).items.first.taps, [ali(d)]); // you have none left
    });
  });

  group('share an item with ticked people', () {
    BillDraft four() => BillDraft.fresh('')
        .addPerson('Ali')
        .addPerson('Siti')
        .addPerson('Abu')
        .addItem(name: 'Jug', priceSen: 2000);

    Set<String> ids(BillDraft d, List<String> names) => {
      for (final p in d.people)
        if (names.contains(p.name)) p.id,
    };

    Map<String, int> amounts(BillDraft d) => {
      for (final s in d.split.shares) d.person(s.personId).name: s.sen,
    };

    test('RM20.00 by three: friends 6.67, payer 6.66, Abu nothing', () {
      var d = four();
      d = d.shareItem(id(d, 'Jug'), ids(d, ['Me', 'Ali', 'Siti']));
      expect(amounts(d), {'Me': 666, 'Ali': 667, 'Siti': 667});
      expect(d.split.sharesTotal, 2000);
      expect(d.canSave, isTrue);
      for (final s in d.split.shares) {
        expect(s.lines.fold(0, (a, l) => a + l.sen), s.sen);
      }
    });

    test('replaces earlier dots, and can be changed again', () {
      var d = four();
      final jug = id(d, 'Jug');
      d = d.tap(jug); // Abu, one unit
      d = d.shareItem(jug, ids(d, ['Siti', 'Ali']));
      expect(d.items.single.shared, isTrue);
      expect(d.items.single.taps.map((t) => d.person(t).name), ['Ali', 'Siti']);
      d = d.shareItem(jug, ids(d, ['Me', 'Abu']));
      expect(amounts(d), {'Me': 1000, 'Abu': 1000});
    });

    test('a payer who did not drink pays nothing', () {
      var d = four();
      d = d.shareItem(id(d, 'Jug'), ids(d, ['Ali', 'Siti', 'Abu']));
      // RM20.00 ÷ 3: 667 + 667 + 666, nothing lost.
      expect(amounts(d), {'Ali': 667, 'Siti': 667, 'Abu': 666});
      expect(d.split.sharesTotal, 2000);
    });

    test('charges follow what each person had', () {
      var d = four().addItem(name: 'Nasi', priceSen: 1000);
      d = d.copyWith(serviceSen: 300); // 10% of RM30.00
      d = d.shareItem(id(d, 'Jug'), ids(d, ['Me', 'Ali']));
      d = d.tap(id(d, 'Nasi')); // Abu
      expect(amounts(d), {'Me': 1100, 'Ali': 1100, 'Abu': 1100});
    });

    test('a shared dish with only one person is pointed out', () {
      var d = four();
      final jug = id(d, 'Jug');
      expect(d.sharedByOne, isEmpty);
      d = d.shareItem(jug, ids(d, ['Ali']));
      expect(d.sharedByOne.single.name, 'Jug');
      d = d.shareItem(jug, ids(d, ['Ali', 'Siti']));
      expect(d.sharedByOne, isEmpty);
    });
  });

  test('equal share working', () {
    expect(equalShareWorking(1800, 3), 'RM18.00 ÷ 3 people = RM6.00 each');
    expect(
      equalShareWorking(2000, 3),
      'RM20.00 ÷ 3 people = RM6.66 to RM6.67 each',
    );
    expect(equalShareWorking(500, 1), 'RM5.00 ÷ 1 person = RM5.00 each');
  });

  group('people', () {
    test(
      'removing a friend removes their dots and hands payer back to you',
      () {
        var d = withItems();
        final a = ali(d);
        d = d.tap(id(d, 'Kopi')).copyWith(payerId: a);
        d = d.removePerson(a);
        expect(d.people.map((p) => p.id), [meId]);
        expect(d.items.first.taps, isEmpty);
        expect(d.payerId, meId);
        expect(d.tapperId, meId);
      },
    );

    test('you cannot be removed', () {
      final d = withItems();
      expect(d.removePerson(meId).people, hasLength(2));
    });

    test('rename keeps the dots', () {
      var d = withItems();
      final a = ali(d);
      d = d.tap(id(d, 'Kopi')).renamePerson(a, 'Ali bin Abu');
      expect(d.person(a).name, 'Ali bin Abu');
      expect(d.items.first.taps, [a]);
    });
  });

  group('editing items', () {
    test('fewer units drops the latest dots', () {
      var d = withItems();
      final kopi = id(d, 'Kopi');
      d = d.tap(kopi).copyWith(tapperId: meId).tap(kopi);
      d = d.updateItem(
        kopi,
        name: 'Kopi O',
        priceSen: 250,
        qty: 1,
        shared: false,
      );
      expect(d.items.first.taps, [ali(d)]);
      expect(d.items.first.priceSen, 250);
    });

    test('making an item shared keeps each person once', () {
      var d = withItems();
      final kopi = id(d, 'Kopi');
      d = d.tap(kopi).tap(kopi);
      d = d.updateItem(kopi, name: 'Kopi', priceSen: 300, qty: 2, shared: true);
      expect(d.items.first.taps, [ali(d)]);
    });
  });

  group('sample receipt', () {
    test(
      'matches the old HTML sample: RM75.00 + RM7.50 + RM4.95 = RM87.45',
      () {
        final t = sampleTotals();
        expect((t.food, t.service, t.sst, t.total), (7500, 750, 495, 8745));
        final d = withSample(BillDraft.fresh(''));
        expect(d.title, 'Restoran Ali Maju');
        expect(d.items, hasLength(5));
        expect(d.mode, ChargeMode.amounts);
        expect(d.split.billTotal, 8745);
        expect(d.canSave, isFalse);
      },
    );

    test('tapped by two: shares add up to the receipt and you never lose', () {
      var d = withSample(BillDraft.fresh('')).addPerson('Ali');
      // Ali: 1 nasi lemak + 1 ice lemon tea = RM22.00. You: the rest.
      d = d.tap(d.items[0].id).tap(d.items[1].id).copyWith(tapperId: meId);
      for (final i in d.items) {
        for (var k = 0; k < i.qty; k++) {
          d = d.tap(i.id);
        }
      }
      expect(d.canSave, isTrue);
      final s = d.split;
      final shares = {for (final p in s.shares) p.personId: p.sen};
      // Exact: Ali 2200 × 8745 ÷ 7500 = 2565.2; you 5300 × 8745 ÷ 7500 = 6179.8.
      expect(shares, {meId: 6179, ali(d): 2566});
      expect(s.sharesTotal, 8745);
      expect(d.receiptCheck, 'Receipt total RM87.45 matches the bill.');
    });

    test('a different printed total is pointed out', () {
      final d = withSample(
        BillDraft.fresh(''),
      ).copyWith(receiptTotalSen: () => 9000);
      expect(d.receiptCheck, contains('Check prices'));
    });
  });

  test('rates: 10% service then 6% SST on food + service', () {
    final d = BillDraft.fresh('')
        .addItem(name: 'Mee', priceSen: 1000)
        .copyWith(mode: ChargeMode.rates, serviceBp: 1000, sstBp: 600);
    expect(d.split.service, 100);
    expect(d.split.sst, 66);
  });

  test('start over keeps your friends, drops the items', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final n = c.read(billDraftProvider.notifier);
    n.set(withItems());
    n.startOver();
    final d = c.read(billDraftProvider);
    expect(d.people.map((p) => p.name), ['Xiang', 'Ali']);
    expect(d.items, isEmpty);
    expect(d.title, isEmpty);
  });

  group('a scanned receipt', () {
    const scan = ReceiptScan(
      shop: 'RESTORAN ALI MAJU',
      items: [
        ScannedItem('Nasi Lemak Ayam', 3, 3600),
        ScannedItem('Kuih', 3, 1000), // 3 for RM10.00
        ScannedItem('Teh Tarik', 1, 300),
      ],
      subtotalSen: 4900,
      serviceSen: 490,
      sstSen: 323,
      roundingSen: 2,
      totalSen: 5715,
    );

    test('becomes items, charges and the total to check against', () {
      final d = withScan(BillDraft.fresh('Xiang').addPerson('Ali'), scan);
      expect(d.title, 'Restoran Ali Maju');
      expect(d.people.map((p) => p.name), ['Xiang', 'Ali']);
      expect(
        [for (final i in d.items) (i.name, i.priceSen, i.qty)],
        [
          ('Nasi Lemak Ayam', 1200, 3),
          ('Kuih ×3', 1000, 1),
          ('Teh Tarik', 300, 1),
        ],
      );
      expect((d.mode, d.serviceSen, d.sstSen), (ChargeMode.amounts, 490, 323));
      // The split has no rounding: compare with the total before it.
      expect(d.receiptTotalSen, 5713);
      expect(d.split.billTotal, 5713);
      expect(d.receiptCheck, 'Receipt total RM57.13 matches the bill.');
      expect(d.scan, same(scan));
      expect(d.tapperId, meId);
    });

    test('starting over or the sample receipt drops the scan notes', () {
      final d = withScan(BillDraft.fresh('Xiang'), scan);
      expect(withSample(d).scan, isNull);
      expect(d.copyWith(title: 'x').scan, same(scan));
    });

    test('a receipt without a shop name keeps the title typed', () {
      final d = withScan(
        BillDraft.fresh('Xiang').copyWith(title: 'Makan malam'),
        const ReceiptScan(items: [ScannedItem('Mee', 1, 600)]),
      );
      expect(d.title, 'Makan malam');
      expect(d.receiptTotalSen, isNull);
    });

    test('title case only for all-capital names', () {
      expect(titleCase('KEDAI KOPI HENG'), 'Kedai Kopi Heng');
      expect(titleCase('Cafe de Bakery'), 'Cafe de Bakery');
    });
  });
}
