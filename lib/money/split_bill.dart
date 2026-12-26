import '../app/strings.dart';
import 'allocate.dart';
import 'sen.dart';

/// One line of a person's working: what it is and how many sen.
///
/// [label] is always written in English here, because it is saved with the
/// bill. Show it with workingLabel (app/saved_text.dart), which turns it into
/// the language chosen, also for bills saved before in another language.
class WorkLine {
  const WorkLine(this.label, this.sen);
  final String label;
  final int sen;

  @override
  String toString() => '$label: ${rm(sen)}';
}

class BillItem {
  const BillItem({
    required this.name,
    required this.priceSen,
    this.qty = 1,
    this.shared = false,
    this.taps = const [],
  });

  final String name;

  /// Price of one unit.
  final int priceSen;
  final int qty;

  /// A shared dish is divided by the people who tapped it.
  final bool shared;

  /// Person ids, one per tap, in the order tapped. For a normal item each tap
  /// is one unit (one dot). For a shared item each person counts once.
  final List<String> taps;

  int get totalSen => priceSen * qty;
}

/// Printed service charge and SST: either rates (basis points, 10% = 1000)
/// or the amounts printed on the receipt.
class BillCharges {
  const BillCharges.rates({this.serviceBp = 0, this.sstBp = 0})
    : serviceSen = null,
      sstSen = null;
  const BillCharges.amounts({required int service, required int sst})
    : serviceSen = service,
      sstSen = sst,
      serviceBp = 0,
      sstBp = 0;
  static const none = BillCharges.rates();

  final int serviceBp;
  final int sstBp;
  final int? serviceSen;
  final int? sstSen;

  /// Worked out once for the whole bill. SST is charged on the
  /// food only: Customs' food and beverage guide (question 8) says service
  /// charge is not subject to service tax. A shop that prints another SST
  /// amount is entered as amounts.
  ({int service, int sst}) forFood(int foodSen) {
    if (serviceSen != null) return (service: serviceSen!, sst: sstSen!);
    final service = percentOf(foodSen, serviceBp);
    return (service: service, sst: percentOf(foodSen, sstBp));
  }
}

class PersonShare {
  const PersonShare({
    required this.personId,
    required this.sen,
    required this.isPayer,
    required this.lines,
  });

  final String personId;

  /// What this person owes for the bill. For the payer, what they keep paid.
  final int sen;
  final bool isPayer;

  /// The working; always adds up to [sen].
  final List<WorkLine> lines;

  /// The last line is a rounding of a sen or so.
  bool get rounded => lines.last.label.startsWith('Rounding');
}

class UntappedItem {
  const UntappedItem(this.name, this.unitsLeft, {required this.shared});
  final String name;
  final int unitsLeft;
  final bool shared;
}

class BillSplit {
  const BillSplit({
    required this.food,
    required this.service,
    required this.sst,
    required this.shares,
    required this.untapped,
  });

  /// Food on the whole receipt, tapped or not.
  final int food;
  final int service;
  final int sst;

  /// In the order people were given. Only people who tapped something.
  final List<PersonShare> shares;
  final List<UntappedItem> untapped;

  /// Friends first, the payer last: what friends pay is what you look for.
  List<PersonShare> get payerLast => [
    ...shares.where((s) => !s.isPayer),
    ...shares.where((s) => s.isPayer),
  ];

  int get billTotal => food + service + sst;
  int get sharesTotal => shares.fold(0, (a, s) => a + s.sen);

  /// Every item tapped and the shares add up to the bill.
  bool get complete =>
      untapped.isEmpty && billTotal > 0 && sharesTotal == billTotal;

  String get working => S.billWorking(
    rm(billTotal),
    rm(food),
    service > 0 ? rm(service) : null,
    sst > 0 ? rm(sst) : null,
  );
}

/// Splits a bill.
///
/// Everyone's exact share is their food plus the same fraction of service
/// charge and SST: exact = food × (bill ÷ all food). Then, so the payer never
/// loses to rounding, the payer's share is rounded down and everyone else
/// shares the rest, each within 1 sen of their exact share. When every item
/// is tapped the shares add up to the bill exactly, and the payer is at most
/// RM0.01 ahead.
BillSplit splitBill({
  required List<String> people,
  required String payerId,
  required List<BillItem> items,
  BillCharges charges = BillCharges.none,
}) {
  final known = people.toSet();
  final food = items.fold(0, (a, it) => a + it.totalSen);
  final ch = charges.forFood(food);
  final bill = food + ch.service + ch.sst;

  // L: a common denominator so shared dishes stay exact.
  var l = 1;
  for (final it in items.where((it) => it.shared)) {
    final n = _sharers(it, known).length;
    if (n > 0) l = _lcm(l, n);
  }

  final foodNum = {for (final p in people) p: BigInt.zero}; // × 1/L
  final foodLines = {for (final p in people) p: <WorkLine>[]};
  final untapped = <UntappedItem>[];

  for (final it in items) {
    if (it.shared) {
      // The payer last: an odd sen goes to a friend, and the payer's share is
      // the one rounded down below. So one shared item needs no rounding line.
      final sharers = _sharers(it, known);
      final who = [
        ...sharers.where((p) => p != payerId),
        ...sharers.where((p) => p == payerId),
      ];
      if (who.isEmpty) {
        if (it.totalSen > 0) {
          untapped.add(UntappedItem(it.name, it.qty, shared: true));
        }
        continue;
      }
      final shown = allocate(it.totalSen, List.filled(who.length, 1));
      for (var i = 0; i < who.length; i++) {
        foodNum[who[i]] =
            foodNum[who[i]]! + BigInt.from(it.totalSen * (l ~/ who.length));
        foodLines[who[i]]!.add(
          WorkLine(
            '${it.name} (${_qtyText(it)}${rm(it.totalSen)} shared ÷ ${who.length})',
            shown[i],
          ),
        );
      }
    } else {
      final counts = <String, int>{};
      for (final id in it.taps.where(known.contains)) {
        counts[id] = (counts[id] ?? 0) + 1;
      }
      final tapped = counts.values.fold(0, (a, b) => a + b);
      if (tapped > it.qty) {
        throw ArgumentError('${it.name}: $tapped taps for ${it.qty} units');
      }
      if (tapped < it.qty && it.priceSen > 0) {
        untapped.add(UntappedItem(it.name, it.qty - tapped, shared: false));
      }
      for (final p in people.where(counts.containsKey)) {
        final k = counts[p]!;
        foodNum[p] = foodNum[p]! + BigInt.from(k * it.priceSen * l);
        foodLines[p]!.add(
          WorkLine('${it.name}: $k × ${rm(it.priceSen)}', k * it.priceSen),
        );
      }
    }
  }

  final tappedPeople = people.where((p) => foodLines[p]!.isNotEmpty).toList();

  // exact_p = foodNum_p × bill ÷ (L × food), as num / den. When all the food
  // is free (RM0.00) but there is a service charge, there is no "how much
  // each ate" to go by, so the people who tapped share it equally.
  final freeFood = food == 0;
  final den = freeFood
      ? BigInt.from(tappedPeople.isEmpty ? 1 : tappedPeople.length)
      : BigInt.from(l) * BigInt.from(food);
  BigInt exactNum(String p) =>
      freeFood ? BigInt.from(bill) : foodNum[p]! * BigInt.from(bill);

  final amounts = <String, int>{};
  if (tappedPeople.contains(payerId)) {
    amounts[payerId] = (exactNum(payerId) ~/ den).toInt(); // round down
  }
  final others = tappedPeople.where((p) => p != payerId).toList();
  if (others.isNotEmpty) {
    final nums = [for (final p in others) exactNum(p)];
    final sum = nums.fold(BigInt.zero, (a, b) => a + b);
    final needed = ((sum + den - BigInt.one) ~/ den).toInt(); // round up
    final floors = [for (final n in nums) (n ~/ den).toInt()];
    var left = needed - floors.fold(0, (a, b) => a + b);
    final rems = [for (final n in nums) n.remainder(den)];
    final order = List.generate(others.length, (i) => i)
      ..sort((a, b) {
        final c = rems[b].compareTo(rems[a]);
        return c != 0 ? c : a.compareTo(b);
      });
    for (final i in order) {
      if (left == 0) break;
      floors[i]++;
      left--;
    }
    for (var i = 0; i < others.length; i++) {
      amounts[others[i]] = floors[i];
    }
  }

  final charge = ch.service + ch.sst;
  final shares = <PersonShare>[];
  for (final p in tappedPeople) {
    final lines = [...foodLines[p]!];
    final myFood = lines.fold(0, (a, w) => a + w.sen);
    if (charge > 0) {
      final names = [
        if (ch.service > 0) 'service charge',
        if (ch.sst > 0) 'SST',
      ].join(' + ');
      lines.add(
        freeFood
            ? WorkLine(
                '${_cap(names)}: ${rm(charge)} ÷ ${tappedPeople.length} people',
                roundDiv(charge, tappedPeople.length),
              )
            : WorkLine(
                '${_cap(names)}: ${rm(myFood)} ÷ ${rm(food)} food × ${rm(charge)}',
                roundDiv(myFood * charge, food),
              ),
      );
    }
    final shown = lines.fold(0, (a, w) => a + w.sen);
    final rounding = amounts[p]! - shown;
    if (rounding != 0) {
      lines.add(
        WorkLine(
          p == payerId ? 'Rounding (payer never loses)' : 'Rounding',
          rounding,
        ),
      );
    }
    shares.add(
      PersonShare(
        personId: p,
        sen: amounts[p]!,
        isPayer: p == payerId,
        lines: lines,
      ),
    );
  }

  return BillSplit(
    food: food,
    service: ch.service,
    sst: ch.sst,
    shares: shares,
    untapped: untapped,
  );
}

List<String> _sharers(BillItem it, Set<String> known) {
  final seen = <String>[];
  for (final id in it.taps) {
    if (known.contains(id) && !seen.contains(id)) seen.add(id);
  }
  return seen;
}

String _qtyText(BillItem it) =>
    it.qty > 1 ? '${it.qty} × ${rm(it.priceSen)} = ' : '';

String _cap(String s) => s[0].toUpperCase() + s.substring(1);

int _gcd(int a, int b) => b == 0 ? a : _gcd(b, a % b);
int _lcm(int a, int b) => a ~/ _gcd(a, b) * b;

// ---------------------------------------------------------------------------
// Friends owe you / you owe

class SavedShare {
  const SavedShare(this.personId, this.sen, {this.paid = false});
  final String personId;
  final int sen;
  final bool paid;
}

class SavedBill {
  const SavedBill({
    required this.payerId,
    required this.meId,
    required this.shares,
  });
  final String payerId;

  /// Which person on the bill is the phone's owner.
  final String meId;
  final List<SavedShare> shares;
}

class OwedSummary {
  const OwedSummary({
    required this.owedToYou,
    required this.peopleOweYou,
    required this.youOwe,
    required this.billsYouOwe,
  });
  final int owedToYou;
  final int peopleOweYou;
  final int youOwe;
  final int billsYouOwe;
}

/// When you paid, unpaid shares of the others are owed to you. When a friend
/// paid, only your own unpaid share matters: you owe it. (The HTML counted
/// both as "friends owe you".)
OwedSummary owedSummary(Iterable<SavedBill> bills) {
  var owed = 0, owedN = 0, owe = 0, oweN = 0;
  for (final b in bills) {
    for (final s in b.shares) {
      if (s.paid || s.personId == b.payerId) continue;
      if (b.payerId == b.meId) {
        owed += s.sen;
        owedN++;
      } else if (s.personId == b.meId) {
        owe += s.sen;
        oweN++;
      }
    }
  }
  return OwedSummary(
    owedToYou: owed,
    peopleOweYou: owedN,
    youOwe: owe,
    billsYouOwe: oweN,
  );
}
