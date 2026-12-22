import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/saved_text.dart';
import '../app/strings.dart';
import '../features/split/bill_draft.dart';
import '../money/dates.dart';
import '../money/split_bill.dart';
import 'database.dart';

/// A saved bill with its people and items.
class SavedBillView {
  const SavedBillView(this.bill, this.people, this.items);
  final BillRow bill;
  final List<BillPersonRow> people;
  final List<BillItemRow> items;

  int get total => bill.foodSen + bill.serviceSen + bill.sstSen;
  DateTime get date => parseNightKey(bill.date);

  BillPersonRow? get payer {
    for (final p in people) {
      if (p.isPayer) return p;
    }
    return null;
  }

  String get payerName => payer?.shownName ?? '';

  Iterable<BillPersonRow> get others => people.where((p) => !p.isPayer);
  int get paidBack => others.where((p) => p.paid).length;
  int get owing =>
      others.where((p) => !p.paid).fold(0, (a, p) => a + p.shareSen);
  bool get settled => others.every((p) => p.paid);

  /// The working saved for [p], as lines. Show each with [workingLabel].
  static List<WorkLine> workingOf(BillPersonRow p) => [
    for (final l in jsonDecode(p.working) as List<dynamic>)
      WorkLine((l as List<dynamic>)[0] as String, l[1] as int),
  ];

  SavedBill toMoney() {
    String meId = '';
    for (final p in people) {
      if (p.isMe) meId = '${p.id}';
    }
    return SavedBill(
      payerId: '${payer?.id}',
      meId: meId,
      shares: [
        for (final p in people) SavedShare('${p.id}', p.shareSen, paid: p.paid),
      ],
    );
  }
}

extension BillPersonName on BillPersonRow {
  /// The name to show: "Me" follows the language chosen.
  String get shownName => personName(name, isMe: isMe);
}

class BillRepo {
  BillRepo(this.db);
  final AppDatabase db;

  /// Saves the bill as it is now. Shares and their working are frozen, so a
  /// later change to the maths never changes what a friend was asked to pay.
  Future<int> save(
    BillDraft d, {
    required DateTime date,
    required DateTime now,
  }) {
    final s = d.split;
    if (!s.complete) throw StateError('Bill is not fully tapped');
    final shares = {for (final p in s.shares) p.personId: p};
    final pos = {for (final (i, p) in d.people.indexed) p.id: i};
    return db.transaction(() async {
      final billId = await db
          .into(db.bills)
          .insert(
            BillsCompanion.insert(
              title: d.title.trim().isEmpty ? S.untitledBill : d.title.trim(),
              date: nightKey(date),
              foodSen: s.food,
              serviceSen: Value(s.service),
              sstSen: Value(s.sst),
              receiptTotalSen: Value(d.receiptTotalSen),
              createdAt: now,
            ),
          );
      for (final p in d.people) {
        final share = shares[p.id];
        final isPayer = p.id == d.payerId;
        // Friends with nothing tapped aren't on the bill; the payer always is.
        if (share == null && !isPayer) continue;
        await db
            .into(db.billPeople)
            .insert(
              BillPeopleCompanion.insert(
                billId: billId,
                position: pos[p.id]!,
                name: p.name,
                isMe: Value(p.isMe),
                isPayer: Value(isPayer),
                shareSen: share?.sen ?? 0,
                working: Value(
                  jsonEncode([
                    for (final l in share?.lines ?? const <WorkLine>[])
                      [l.label, l.sen],
                  ]),
                ),
                paid: Value(isPayer),
              ),
            );
      }
      for (final (i, it) in d.items.indexed) {
        await db
            .into(db.billItems)
            .insert(
              BillItemsCompanion.insert(
                billId: billId,
                position: i,
                name: it.name,
                priceSen: it.priceSen,
                qty: it.qty,
                shared: Value(it.shared),
                taps: Value(it.taps.map((t) => pos[t]).join(',')),
              ),
            );
      }
      return billId;
    });
  }

  Future<List<SavedBillView>> load() async {
    final bills =
        await (db.select(db.bills)..orderBy([
              (b) => OrderingTerm.desc(b.date),
              (b) => OrderingTerm.desc(b.createdAt),
            ]))
            .get();
    final people = await (db.select(
      db.billPeople,
    )..orderBy([(p) => OrderingTerm(expression: p.position)])).get();
    final items = await (db.select(
      db.billItems,
    )..orderBy([(i) => OrderingTerm(expression: i.position)])).get();
    return [
      for (final b in bills)
        SavedBillView(
          b,
          people.where((p) => p.billId == b.id).toList(),
          items.where((i) => i.billId == b.id).toList(),
        ),
    ];
  }

  Stream<List<SavedBillView>> watch() async* {
    yield await load();
    await for (final _ in db.tableUpdates(
      TableUpdateQuery.onAllTables([db.bills, db.billPeople, db.billItems]),
    )) {
      yield await load();
    }
  }

  Future<void> setPaid(int personRowId, bool paid) =>
      (db.update(db.billPeople)..where((p) => p.id.equals(personRowId))).write(
        BillPeopleCompanion(paid: Value(paid)),
      );

  Future<void> delete(int billId) =>
      (db.delete(db.bills)..where((b) => b.id.equals(billId))).go();
}

final billRepoProvider = Provider<BillRepo>(
  (ref) => BillRepo(ref.watch(databaseProvider)),
);

final billsProvider = StreamProvider<List<SavedBillView>>(
  (ref) => ref.watch(billRepoProvider).watch(),
);

/// Friends owe you / you owe, across all saved bills.
final owedProvider = Provider<OwedSummary?>((ref) {
  final bills = ref.watch(billsProvider).value;
  if (bills == null) return null;
  return owedSummary(bills.map((b) => b.toMoney()));
});

/// Names used on earlier bills, most recent first, for quick picking.
final knownFriendsProvider = Provider<List<String>>((ref) {
  final bills = ref.watch(billsProvider).value ?? const [];
  final seen = <String>{};
  for (final b in bills) {
    for (final p in b.people) {
      if (!p.isMe && p.name.trim().isNotEmpty) seen.add(p.name.trim());
    }
  }
  return seen.toList();
});
