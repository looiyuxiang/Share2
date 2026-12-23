import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/saved_text.dart';
import '../../app/strings.dart';
import '../../import/receipt_parser.dart';
import '../../money/sen.dart';
import '../../money/split_bill.dart';

class DraftPerson {
  const DraftPerson({required this.id, required this.name, this.isMe = false});
  final String id;
  final String name;
  final bool isMe;

  DraftPerson withName(String n) => DraftPerson(id: id, name: n, isMe: isMe);

  /// The name to show: "Me" follows the language chosen.
  String get shownName => personName(name, isMe: isMe);
}

class DraftItem {
  const DraftItem({
    required this.id,
    required this.name,
    required this.priceSen,
    this.qty = 1,
    this.shared = false,
    this.taps = const [],
  });
  final String id;
  final String name;

  /// Price of one unit.
  final int priceSen;
  final int qty;
  final bool shared;

  /// Person ids in tap order. Normal item: one per unit. Shared: one each.
  final List<String> taps;

  int get totalSen => priceSen * qty;
  int tapsBy(String personId) => taps.where((t) => t == personId).length;

  /// Every unit taken. A shared dish never fills up: anyone else can still
  /// tap to join it.
  bool get full => !shared && taps.length >= qty;

  DraftItem copyWith({
    String? name,
    int? priceSen,
    int? qty,
    bool? shared,
    List<String>? taps,
  }) => DraftItem(
    id: id,
    name: name ?? this.name,
    priceSen: priceSen ?? this.priceSen,
    qty: qty ?? this.qty,
    shared: shared ?? this.shared,
    taps: taps ?? this.taps,
  );

  BillItem toMoney() => BillItem(
    name: name,
    priceSen: priceSen,
    qty: qty,
    shared: shared,
    taps: taps,
  );
}

/// Printed service charge and SST: the amounts on the receipt, or rates.
enum ChargeMode { amounts, rates }

const meId = 'me';

/// Tapping for everyone at once: the item is shared by all on the bill.
const everyoneId = 'everyone';

/// A bill being split. Immutable: every change returns a new draft.
class BillDraft {
  const BillDraft({
    this.title = '',
    required this.people,
    this.items = const [],
    this.mode = ChargeMode.amounts,
    this.serviceSen = 0,
    this.sstSen = 0,
    this.serviceBp = 0,
    this.sstBp = 0,
    this.payerId = meId,
    this.tapperId = meId,
    this.receiptTotalSen,
    this.sampleReceipt = false,
    this.scan,
    this.nextId = 1,
  });

  factory BillDraft.fresh(String myName) => BillDraft(
    people: [
      DraftPerson(
        id: meId,
        name: myName.trim().isEmpty ? S.me : myName.trim(),
        isMe: true,
      ),
    ],
  );

  final String title;
  final List<DraftPerson> people;
  final List<DraftItem> items;
  final ChargeMode mode;
  final int serviceSen;
  final int sstSen;
  final int serviceBp;
  final int sstBp;

  /// Who paid the whole bill.
  final String payerId;

  /// Whose taps are added right now: a person, or [everyoneId].
  final String tapperId;
  final int? receiptTotalSen;
  final bool sampleReceipt;

  /// Read from a receipt photo: shown so the seller checks every line.
  final ReceiptScan? scan;
  final int nextId;

  BillDraft copyWith({
    String? title,
    List<DraftPerson>? people,
    List<DraftItem>? items,
    ChargeMode? mode,
    int? serviceSen,
    int? sstSen,
    int? serviceBp,
    int? sstBp,
    String? payerId,
    String? tapperId,
    int? Function()? receiptTotalSen,
    bool? sampleReceipt,
    ReceiptScan? Function()? scan,
    int? nextId,
  }) => BillDraft(
    title: title ?? this.title,
    people: people ?? this.people,
    items: items ?? this.items,
    mode: mode ?? this.mode,
    serviceSen: serviceSen ?? this.serviceSen,
    sstSen: sstSen ?? this.sstSen,
    serviceBp: serviceBp ?? this.serviceBp,
    sstBp: sstBp ?? this.sstBp,
    payerId: payerId ?? this.payerId,
    tapperId: tapperId ?? this.tapperId,
    receiptTotalSen: receiptTotalSen != null
        ? receiptTotalSen()
        : this.receiptTotalSen,
    sampleReceipt: sampleReceipt ?? this.sampleReceipt,
    scan: scan != null ? scan() : this.scan,
    nextId: nextId ?? this.nextId,
  );

  DraftPerson person(String id) => people.firstWhere((p) => p.id == id);

  BillCharges get charges => mode == ChargeMode.amounts
      ? BillCharges.amounts(service: serviceSen, sst: sstSen)
      : BillCharges.rates(serviceBp: serviceBp, sstBp: sstBp);

  BillSplit get split => splitBill(
    people: [for (final p in people) p.id],
    payerId: payerId,
    items: [for (final i in items) i.toMoney()],
    charges: charges,
  );

  bool get canSave => split.complete;

  /// How many taps are missing: one for each unit nobody has.
  int get tapsLeft =>
      split.untapped.fold(0, (a, u) => a + (u.shared ? 1 : u.unitsLeft));

  // ---- people

  BillDraft addPerson(String name) {
    final id = 'p$nextId';
    return copyWith(
      people: [
        ...people,
        DraftPerson(id: id, name: name.trim()),
      ],
      tapperId: id,
      nextId: nextId + 1,
    );
  }

  BillDraft renamePerson(String id, String name) => copyWith(
    people: [for (final p in people) p.id == id ? p.withName(name.trim()) : p],
  );

  /// Removes a friend and their taps. You can't be removed.
  BillDraft removePerson(String id) {
    if (id == meId) return this;
    return copyWith(
      people: people.where((p) => p.id != id).toList(),
      items: [
        for (final i in items)
          _withTaps(i, i.taps.where((t) => t != id).toList()),
      ],
      payerId: payerId == id ? meId : payerId,
      tapperId: tapperId == id || people.length < 3 ? meId : tapperId,
    );
  }

  // ---- tapping: who had what

  /// Tapping an item for the current person.
  ///
  /// One of it, or a shared dish: on, and tapped again off. A second person
  /// on one item shares it. Two or more of it: each tap takes one more, until
  /// none are left. Everyone: shared by all, and tapped again by nobody.
  BillDraft tap(String itemId) => _onItem(itemId, (i) {
    if (tapperId == everyoneId) {
      final all = [for (final p in people) p.id];
      return i.shared && i.taps.length == all.length
          ? i.copyWith(shared: false, taps: const [])
          : i.copyWith(shared: true, taps: all);
    }
    if (i.shared || i.qty == 1) {
      return _withTaps(i, [
        ...i.taps.where((t) => t != tapperId),
        if (!i.taps.contains(tapperId)) tapperId,
      ]);
    }
    return i.full ? i : i.copyWith(taps: [...i.taps, tapperId]);
  });

  /// One item is shared as soon as two people have it. A dish of more units
  /// stays shared until nobody has it.
  static DraftItem _withTaps(DraftItem i, List<String> taps) => i.copyWith(
    taps: taps,
    shared: i.qty == 1 ? taps.length > 1 : i.shared && taps.isNotEmpty,
  );

  /// Takes one of the current person's units off.
  BillDraft untap(String itemId) => _onItem(itemId, (i) {
    final at = i.taps.lastIndexOf(tapperId);
    return at < 0 ? i : _withTaps(i, [...i.taps]..removeAt(at));
  });

  /// Makes the item a shared dish, split by exactly these people.
  BillDraft shareItem(String itemId, Set<String> personIds) => _onItem(
    itemId,
    (i) => i.copyWith(
      shared: true,
      taps: [
        for (final p in people)
          if (personIds.contains(p.id)) p.id,
      ],
    ),
  );

  /// Shared dishes that only one person joined, on a bill with friends.
  /// Easy to do by mistake, and that person would pay for the whole dish.
  Iterable<DraftItem> get sharedByOne => people.length < 2
      ? const []
      : items.where((i) => i.shared && i.taps.length == 1);

  // ---- items

  BillDraft addItem({
    required String name,
    required int priceSen,
    int qty = 1,
    bool shared = false,
  }) => copyWith(
    items: [
      ...items,
      DraftItem(
        id: 'i$nextId',
        name: name.trim(),
        priceSen: priceSen,
        qty: qty < 1 ? 1 : qty,
        shared: shared,
      ),
    ],
    nextId: nextId + 1,
  );

  /// Changing quantity below the dots drops the latest dots. Switching
  /// between shared and not keeps each person at most once / one per unit.
  BillDraft updateItem(
    String id, {
    required String name,
    required int priceSen,
    required int qty,
    required bool shared,
  }) => _onItem(id, (i) {
    var taps = i.taps;
    if (shared && !i.shared) {
      taps = taps.toSet().toList();
    }
    final q = qty < 1 ? 1 : qty;
    if (!shared && taps.length > q) taps = taps.sublist(0, q);
    return i.copyWith(
      name: name.trim(),
      priceSen: priceSen,
      qty: q,
      shared: shared,
      taps: taps,
    );
  });

  BillDraft removeItem(String id) =>
      copyWith(items: items.where((i) => i.id != id).toList());

  BillDraft _onItem(String id, DraftItem Function(DraftItem) f) =>
      copyWith(items: [for (final i in items) i.id == id ? f(i) : i]);

  // ---- receipt check

  /// Compares the printed total with the bill worked out from the items.
  String? get receiptCheck {
    final printed = receiptTotalSen;
    if (printed == null || printed == 0) return null;
    final bill = split.billTotal;
    if (printed == bill) return S.receiptMatches(rm(printed));
    return S.receiptDiffers(rm(printed), rm(bill));
  }
}

// ---- the sample receipt (same items as the old HTML app)

const sampleShop = 'Restoran Ali Maju';
const sampleItems = [
  ('Nasi Lemak Ayam', 1200, 3),
  ('Ice Lemon Tea', 1000, 2),
  ('Roti Canai', 200, 2),
  ('Teh Tarik', 300, 2),
  ('Maggi Goreng', 900, 1),
];
const sampleServiceBp = 1000; // 10%
const sampleSstBp = 600; // 6%

/// The receipt prints service charge on food and SST on food + service.
({int food, int service, int sst, int total}) sampleTotals() {
  final food = sampleItems.fold(0, (a, x) => a + x.$2 * x.$3);
  final service = percentOf(food, sampleServiceBp);
  final sst = percentOf(food + service, sampleSstBp);
  return (food: food, service: service, sst: sst, total: food + service + sst);
}

BillDraft withSample(BillDraft d) {
  final t = sampleTotals();
  var out = BillDraft(
    title: sampleShop,
    people: d.people,
    payerId: meId,
    tapperId: meId,
    nextId: d.nextId,
  );
  for (final (name, price, qty) in sampleItems) {
    out = out.addItem(name: name, priceSen: price, qty: qty);
  }
  return out.copyWith(
    mode: ChargeMode.amounts,
    serviceSen: t.service,
    sstSen: t.sst,
    receiptTotalSen: () => t.total,
    sampleReceipt: true,
  );
}

// ---- a scanned receipt

/// A draft from a receipt photo, keeping the people already added. A line
/// whose price can't be shared out evenly per unit ("3 for RM10.00") stays
/// one item with the quantity in its name.
BillDraft withScan(BillDraft d, ReceiptScan s) {
  var out = BillDraft(
    title: s.shop.isEmpty ? d.title : titleCase(s.shop),
    people: d.people,
    payerId: d.people.any((p) => p.id == d.payerId) ? d.payerId : meId,
    tapperId: meId,
    nextId: d.nextId,
  );
  for (final i in s.items) {
    out = i.qty > 1 && i.lineSen % i.qty == 0
        ? out.addItem(name: i.name, priceSen: i.lineSen ~/ i.qty, qty: i.qty)
        : out.addItem(
            name: i.qty > 1 ? '${i.name} ×${i.qty}' : i.name,
            priceSen: i.lineSen,
          );
  }
  return out.copyWith(
    mode: ChargeMode.amounts,
    serviceSen: s.serviceSen,
    sstSen: s.sstSen,
    receiptTotalSen: () => s.totalBeforeRounding,
    scan: () => s,
  );
}

/// "RESTORAN ALI MAJU" → "Restoran Ali Maju". Mixed case is kept.
String titleCase(String s) {
  if (s != s.toUpperCase()) return s;
  return s
      .toLowerCase()
      .split(' ')
      .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
      .join(' ');
}

// ---- state

class BillDraftNotifier extends Notifier<BillDraft> {
  @override
  BillDraft build() => BillDraft.fresh('');

  void set(BillDraft d) => state = d;
  void update(BillDraft Function(BillDraft) f) => state = f(state);

  /// Starts over, keeping the friends already added.
  void startOver() =>
      state = BillDraft(people: state.people, nextId: state.nextId);
}

/// Kept while the app is open, so leaving the screen doesn't lose a bill.
final billDraftProvider = NotifierProvider<BillDraftNotifier, BillDraft>(
  BillDraftNotifier.new,
);
