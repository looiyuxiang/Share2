import 'package:flutter_riverpod/flutter_riverpod.dart';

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

  /// Every unit taken, so the card dims. A shared dish never fills up:
  /// anyone else can still tap to join it.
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
    this.scanned = false,
    this.printedSubtotalSen,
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

  /// Whose taps the item dots are adding right now.
  final String tapperId;
  final int? receiptTotalSen;
  final bool sampleReceipt;

  /// Items were read from a receipt photo: the seller should check them.
  final bool scanned;

  /// The subtotal printed on a scanned receipt, to check the items read.
  final int? printedSubtotalSen;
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
    bool? scanned,
    int? Function()? printedSubtotalSen,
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
    scanned: scanned ?? this.scanned,
    printedSubtotalSen: printedSubtotalSen != null
        ? printedSubtotalSen()
        : this.printedSubtotalSen,
    nextId: nextId ?? this.nextId,
  );

  bool get isEmpty => items.isEmpty && people.length == 1 && title.isEmpty;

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
          i.copyWith(taps: i.taps.where((t) => t != id).toList()),
      ],
      payerId: payerId == id ? meId : payerId,
      tapperId: tapperId == id ? meId : tapperId,
    );
  }

  // ---- tapping: one dot per unit

  /// Adds a dot for the current person. A normal item takes one unit if any
  /// are left. A shared dish adds the person once.
  BillDraft tap(String itemId) => _onItem(itemId, (i) {
    if (i.shared) {
      return i.taps.contains(tapperId)
          ? i
          : i.copyWith(taps: [...i.taps, tapperId]);
    }
    return i.taps.length >= i.qty ? i : i.copyWith(taps: [...i.taps, tapperId]);
  });

  /// Takes one of the current person's dots off.
  BillDraft untap(String itemId) => _onItem(itemId, (i) {
    final at = i.taps.lastIndexOf(tapperId);
    if (at < 0) return i;
    return i.copyWith(taps: [...i.taps]..removeAt(at));
  });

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

  /// Compares a scanned receipt's printed subtotal with the items read.
  String? get subtotalCheck {
    final printed = printedSubtotalSen;
    if (!scanned || printed == null) return null;
    final food = items.fold(0, (a, i) => a + i.totalSen);
    if (printed == food) return S.subtotalMatches(rm(printed));
    return S.subtotalDiffers(rm(printed), rm(food));
  }
}

/// A new bill from a scanned receipt, keeping the friends already added.
/// Service charge and SST are the amounts printed. A rounding line is left
/// out of the bill (it is cash rounding), so the printed total is compared
/// without it.
BillDraft withReceipt(BillDraft d, ReceiptRead r) {
  var out = BillDraft(
    title: r.shop.isEmpty ? S.scannedBillTitle : r.shop,
    people: d.people,
    payerId: meId,
    tapperId: meId,
    nextId: d.nextId,
  );
  for (final i in r.items) {
    out = out.addItem(name: i.name, priceSen: i.priceSen, qty: i.qty);
  }
  final total = r.totalSen;
  return out.copyWith(
    mode: ChargeMode.amounts,
    serviceSen: r.serviceSen,
    sstSen: r.sstSen,
    receiptTotalSen: () => total == null ? null : total - r.roundingSen,
    scanned: true,
    printedSubtotalSen: () => r.subtotalSen,
  );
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
