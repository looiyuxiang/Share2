import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/app/strings.dart';
import 'package:share2_money/features/split/bill_draft.dart';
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
      // One person in, but others can still join: not dimmed as full.
      expect(d.items[1].full, isFalse);
      d = d.tap(satay).copyWith(tapperId: meId).tap(satay);
      expect(d.items[1].taps, [ali(d), meId]);
      expect(d.items[1].full, isFalse);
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

  group('scanned receipt', () {
    const read = ReceiptRead(
      shop: 'Kedai Kopi',
      items: [
        ReadItem(name: 'Nasi Lemak', priceSen: 1200, qty: 2),
        ReadItem(name: 'Teh Tarik', priceSen: 300, qty: 1),
      ],
      subtotalSen: 2700,
      serviceSen: 270,
      sstSen: 178,
      roundingSen: 2,
      totalSen: 3150,
    );

    test(
      'keeps friends, uses printed charges, total checked without rounding',
      () {
        final d = withReceipt(BillDraft.fresh('Aina').addPerson('Ali'), read);
        expect(d.people.map((p) => p.name), ['Aina', 'Ali']);
        expect(d.title, 'Kedai Kopi');
        expect(d.items.map((i) => (i.name, i.priceSen, i.qty)), [
          ('Nasi Lemak', 1200, 2),
          ('Teh Tarik', 300, 1),
        ]);
        expect(
          (d.mode, d.serviceSen, d.sstSen),
          (ChargeMode.amounts, 270, 178),
        );
        // 31.50 printed − 0.02 rounding = 31.48 = 27.00 + 2.70 + 1.78
        expect(d.receiptTotalSen, 3148);
        expect(d.receiptCheck, S.receiptMatches('RM31.48'));
        expect(d.subtotalCheck, S.subtotalMatches('RM27.00'));
        expect(d.scanned, isTrue);
      },
    );

    test('a misread item shows in the subtotal check', () {
      final d = withReceipt(BillDraft.fresh(''), read);
      final fixed = d.updateItem(
        d.items.last.id,
        name: 'Teh Tarik',
        priceSen: 800,
        qty: 1,
        shared: false,
      );
      expect(fixed.subtotalCheck, S.subtotalDiffers('RM27.00', 'RM32.00'));
    });

    test('no shop name: a plain title', () {
      final d = withReceipt(
        BillDraft.fresh(''),
        const ReceiptRead(
          items: [ReadItem(name: 'Kopi', priceSen: 250, qty: 1)],
        ),
      );
      expect(d.title, S.scannedBillTitle);
      expect(d.receiptTotalSen, isNull);
      expect(d.subtotalCheck, isNull);
    });
  });
}
