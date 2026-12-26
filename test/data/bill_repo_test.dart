import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/data/bill_repo.dart';
import 'package:share2_money/data/database.dart';
import 'package:share2_money/features/split/bill_draft.dart';
import 'package:share2_money/features/split/bill_messages.dart';
import 'package:share2_money/money/dates.dart';
import 'package:share2_money/money/split_bill.dart';

void main() {
  late AppDatabase db;
  late BillRepo repo;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = BillRepo(db);
  });
  tearDown(() => db.close());

  final now = DateTime(2026, 12, 17, 21, 42);

  /// Sample receipt: Ali had 1 nasi lemak + 1 ice lemon tea, you the rest.
  BillDraft tapped({bool aliPaid = false}) {
    var d = withSample(BillDraft.fresh('Xiang')).addPerson('Ali');
    d = d.tap(d.items[0].id).tap(d.items[1].id).copyWith(tapperId: meId);
    for (final i in d.items) {
      for (var k = 0; k < i.qty; k++) {
        d = d.tap(i.id);
      }
    }
    final ali = d.people.firstWhere((p) => p.name == 'Ali').id;
    return d.copyWith(payerId: aliPaid ? ali : meId);
  }

  Future<SavedBillView> only() async => (await repo.load()).single;

  test('saving freezes each share and its working', () async {
    await repo.save(tapped(), date: day(2026, 12, 17), now: now);
    final b = await only();
    expect(b.bill.title, 'Restoran Ali Maju');
    expect(b.total, 8700);
    expect(b.bill.receiptTotalSen, 8700);
    expect(
      b.people.map((p) => '${p.name} ${p.shareSen} ${p.isPayer} ${p.paid}'),
      ['Xiang 6148 true true', 'Ali 2552 false false'],
    );
    final ali = b.people[1];
    final lines = SavedBillView.workingOf(ali);
    expect(lines.fold(0, (a, l) => a + l.sen), 2552);
    expect(lines.first.label, 'Nasi Lemak Ayam: 1 × RM12.00');
    expect(b.items, hasLength(5));
    expect(b.items.first.taps, '1,0,0'); // Ali first, then you twice
  });

  test('an unfinished bill cannot be saved', () async {
    final d = withSample(BillDraft.fresh(''));
    expect(
      () => repo.save(d, date: day(2026, 12, 17), now: now),
      throwsStateError,
    );
  });

  test('you paid: Ali owes you until marked paid (bug 4)', () async {
    await repo.save(tapped(), date: day(2026, 12, 17), now: now);
    var o = owedSummary((await repo.load()).map((b) => b.toMoney()));
    expect(o.owedToYou, 2552);
    expect(o.youOwe, 0);

    await repo.setPaid((await only()).people[1].id, true);
    final b = await only();
    expect(b.settled, isTrue);
    o = owedSummary([b.toMoney()]);
    expect(o.owedToYou, 0);
  });

  test(
    'Ali paid: you owe your share, nothing is owed to you (bug 4)',
    () async {
      await repo.save(tapped(aliPaid: true), date: day(2026, 12, 17), now: now);
      final b = await only();
      // Exact here: 5300 and 2200 × 8700 ÷ 7500, so nothing to round.
      expect(b.people.map((p) => p.shareSen), [6148, 2552]);
      expect(groupMessage(b), contains('Ali paid. Please pay back:'));
      expect(personMessage(b, b.people[0]), contains('Please pay Ali.'));
      final o = owedSummary([b.toMoney()]);
      expect(o.owedToYou, 0);
      expect(o.youOwe, 6148);
    },
  );

  test('a payer who ate nothing is still on the bill', () async {
    var d = BillDraft.fresh(
      '',
    ).addItem(name: 'Kopi', priceSen: 300).addPerson('Ali');
    d = d.tap(d.items.single.id);
    await repo.save(d, date: day(2026, 12, 17), now: now);
    final b = await only();
    expect(b.payer!.name, 'Me');
    expect(b.payer!.shareSen, 0);
    expect(b.others.single.shareSen, 300);
  });

  test('deleting a bill removes its people and items', () async {
    final id = await repo.save(tapped(), date: day(2026, 12, 17), now: now);
    await repo.delete(id);
    expect(await repo.load(), isEmpty);
    expect(await db.select(db.billPeople).get(), isEmpty);
    expect(await db.select(db.billItems).get(), isEmpty);
  });

  test('WhatsApp messages show the working', () async {
    await repo.save(tapped(), date: day(2026, 12, 17), now: now);
    final b = await only();
    final msg = personMessage(b, b.people[1]);
    expect(
      msg,
      startsWith('Hi Ali! Your share for Restoran Ali Maju (Thu 17 Dec 2026):'),
    );
    expect(msg, contains('• Nasi Lemak Ayam: 1 × RM12.00 = RM12.00'));
    expect(msg, contains('Total: RM25.52'));
    expect(msg, contains('Please pay me.'));
    expect(groupMessage(b), contains('I paid. Please pay back:'));
    expect(groupMessage(b), contains('• Ali: RM25.52'));
    final uri = whatsAppUri('Hi & bye');
    expect(uri.toString(), 'whatsapp://send?text=Hi%20%26%20bye');
  });
}
