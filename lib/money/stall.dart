import '../app/strings.dart';
import 'allocate.dart';
import 'dates.dart';
import 'sen.dart';

/// One stall on one night, as the seller entered it.
class StallEntry {
  const StallEntry({
    this.placeId,
    this.runBy = '',
    this.floatStart,
    this.floatEnd,
    this.sold = 0,
    this.fee = 0,
    this.cashForSupplies = 0,
    this.cashTaken = 0,
    this.goodsCost = 0,
    this.feeFromBox = false,
  });

  final String? placeId;
  final String runBy;

  /// Cash in the box when opening and when packing up. Null until entered.
  final int? floatStart;
  final int? floatEnd;
  final int sold;
  final int fee;

  /// Cash paid out of the box for supplies (ice, gas) during the night.
  final int cashForSupplies;

  /// Cash taken out of the box for yourself. It was a sale, not a cost.
  final int cashTaken;

  /// What tonight's goods cost, paid from outside the box: chicken, rice.
  final int goodsCost;

  /// The stall fee was paid out of the box.
  final bool feeFromBox;
  int get _feeFromBox => feeFromBox ? fee : 0;

  bool get packedUp => floatStart != null && floatEnd != null;

  /// Cash sales = float at end − float at start + everything that left the box
  /// during the night: cash for supplies, cash taken, and the stall fee if it
  /// was paid from the box. Without the fee here it would be taken off twice:
  /// once as missing sales and once as a cost.
  int get cashSales => packedUp
      ? floatEnd! - floatStart! + cashForSupplies + cashTaken + _feeFromBox
      : 0;

  String get cashWorking => packedUp
      ? S.cashWorking(
          rm(cashSales),
          rm(floatEnd!),
          rm(floatStart!),
          rm(cashForSupplies),
          rm(cashTaken),
          fee: _feeFromBox == 0 ? null : rm(_feeFromBox),
        )
      : S.notPackedUp;
}

/// A bulk buy whose cost is spread over the nights it lasts.
class StockBuy {
  const StockBuy({
    required this.id,
    required this.name,
    required this.date,
    required this.cost,
    required this.nights,
  });
  final String id;
  final String name;
  final DateTime date;
  final int cost;
  final int nights;
}

class StockCharge {
  const StockCharge({
    required this.buyId,
    required this.name,
    required this.sen,
    required this.cost,
    required this.nights,
  });
  final String buyId;
  final String name;
  final int sen;
  final int cost;
  final int nights;

  /// What was bought; a cost added without a note has no name.
  String get label => name.isEmpty ? S.stallGoods : name;

  String get working => S.stockWorking(label, rm(cost), nights);
}

class StockSpread {
  const StockSpread(this.byNight, this.nightsUsed);
  final Map<DateTime, List<StockCharge>> byNight;
  final Map<String, int> nightsUsed;

  List<StockCharge> on(DateTime night) => byNight[night] ?? const [];
}

/// Charges each buy to the next [StockBuy.nights] selling nights from the day
/// it was bought. The parts always add up to the cost and none goes below
/// zero (the HTML could give 1, 1, 1, −1 sen).
StockSpread spreadStock(List<StockBuy> buys, Iterable<DateTime> sellingNights) {
  final nights = sellingNights.toSet().toList()..sort();
  final byNight = <DateTime, List<StockCharge>>{};
  final used = <String, int>{};
  for (final b in buys) {
    if (b.nights <= 0) throw ArgumentError('${b.name}: nights must be > 0');
    final parts = allocate(b.cost, List.filled(b.nights, 1));
    final mine = nights
        .where((n) => !n.isBefore(b.date))
        .take(b.nights)
        .toList();
    used[b.id] = mine.length;
    for (var i = 0; i < mine.length; i++) {
      (byNight[mine[i]] ??= []).add(
        StockCharge(
          buyId: b.id,
          name: b.name,
          sen: parts[i],
          cost: b.cost,
          nights: b.nights,
        ),
      );
    }
  }
  return StockSpread(byNight, used);
}

/// A night's QR money in. It can come from two places: one total typed at
/// pack up, and single payments added by hand, from screenshots or from a
/// statement. The total already has the single payments inside it, so the two
/// are never added together: the bigger one counts.
class NightQr {
  const NightQr({this.total, this.payments = 0, this.count = 0});

  /// The total typed at pack up. Null when none was typed.
  final int? total;

  /// The single business payments in, added up, and how many there are.
  final int payments;
  final int count;

  bool get usesTotal => total != null && total! >= payments;
  int get sen => usesTotal ? total! : payments;

  /// Says which one counts. Null when there is only one of them.
  String? get working => total == null || count == 0
      ? null
      : usesTotal
      ? S.qrUsesTotal(rm(total!), rm(payments), count)
      : S.qrUsesPayments(rm(total!), rm(payments), count);
}

enum SplitBy { none, sold, cashSales }

class StallResult {
  const StallResult({
    required this.entry,
    required this.cashSales,
    required this.qrIn,
    required this.sharedCosts,
  });
  final StallEntry entry;
  final int cashSales;

  /// This stall's part of the night's QR money in.
  final int qrIn;

  /// This stall's part of QR money out and stock.
  final int sharedCosts;

  int get sales => cashSales + qrIn;
  int get costs =>
      entry.cashForSupplies + entry.fee + entry.goodsCost + sharedCosts;
  int get profit => sales - costs;

  /// Null when no number sold was entered.
  PerItem? get perItem => PerItem.of(sales, costs, entry.sold);

  String get working =>
      S.stallWorking(profitText(profit), rm(sales), rm(costs));
}

class NightResult {
  const NightResult({
    required this.date,
    required this.resting,
    required this.stalls,
    required this.qrIn,
    required this.qrOut,
    required this.stock,
    required this.splitBy,
  });

  final DateTime date;
  final bool resting;
  final List<StallResult> stalls;
  final int qrIn;
  final int qrOut;
  final List<StockCharge> stock;
  final SplitBy splitBy;

  int _sum(int Function(StallResult) f) => stalls.fold(0, (a, s) => a + f(s));

  int get cashSales => _sum((s) => s.cashSales);
  int get cashForSupplies => _sum((s) => s.entry.cashForSupplies);
  int get cashTaken => _sum((s) => s.entry.cashTaken);
  int get fees => _sum((s) => s.entry.fee);
  int get goodsCost => _sum((s) => s.entry.goodsCost);
  int get sold => _sum((s) => s.entry.sold);
  int get stockSen => stock.fold(0, (a, c) => a + c.sen);

  int get sales => cashSales + qrIn;
  int get costs => cashForSupplies + qrOut + fees + goodsCost + stockSen;
  int get profit => sales - costs;

  /// Null unless every stall entered its number sold: one stall's count must
  /// not be divided into the sales of two.
  PerItem? get perItem => stalls.every((s) => s.entry.sold > 0)
      ? PerItem.of(sales, costs, sold)
      : null;

  String get perItemWorking => S.eachNightWorking(sold);

  bool get packedUp => stalls.any((s) => s.entry.packedUp);

  /// A selling night: cash counted or customers paid by QR.
  bool get selling => !resting && (packedUp || qrIn > 0);

  /// Shows in the month: selling, or money went out (a rest-day ice payment
  /// is still a cost; the HTML dropped it).
  bool get counts => selling || qrIn > 0 || qrOut > 0 || stockSen > 0;

  String get working =>
      S.nightWorking(profitText(profit), rm(cashSales), rm(qrIn), rm(costs));

  String get costsWorking => S.costsWorking(
    rm(costs),
    rm(fees),
    rm(cashForSupplies),
    rm(qrOut),
    rm(stockSen),
    goods: goodsCost == 0 ? null : rm(goodsCost),
  );
}

/// "Profit RM84.50" or "Loss RM12.00", in the language chosen.
String profitText(int sen) => '${sen < 0 ? S.rugi : S.untung} ${rm(sen.abs())}';

/// Works out one night. Night profit = cash sales + business QR in −
/// (stall fee + cash for supplies + tonight's goods + business QR out + stock
/// share).
///
/// With two or more stalls, QR money and shared costs (QR out and stock) are
/// split by number sold if every stall entered it, otherwise by cash sales.
NightResult calcNight({
  required DateTime date,
  List<StallEntry> stalls = const [],
  int qrIn = 0,
  int qrOut = 0,
  List<StockCharge> stock = const [],
  bool resting = false,
}) {
  // Resting hides the stall records but keeps them (the HTML deleted them).
  final st = resting ? const <StallEntry>[] : stalls;
  final stockSen = stock.fold(0, (a, c) => a + c.sen);
  var splitBy = SplitBy.none;
  var qrParts = <int>[];
  var costParts = <int>[];
  if (st.isNotEmpty) {
    List<int> weights;
    if (st.length == 1) {
      weights = const [1];
    } else if (st.every((s) => s.sold > 0)) {
      splitBy = SplitBy.sold;
      weights = [for (final s in st) s.sold];
    } else {
      splitBy = SplitBy.cashSales;
      weights = [for (final s in st) s.cashSales < 0 ? 0 : s.cashSales];
    }
    qrParts = allocate(qrIn, weights);
    costParts = allocate(qrOut + stockSen, weights);
  }
  return NightResult(
    date: date,
    resting: resting,
    qrIn: qrIn,
    qrOut: qrOut,
    stock: stock,
    splitBy: splitBy,
    stalls: [
      for (var i = 0; i < st.length; i++)
        StallResult(
          entry: st[i],
          cashSales: st[i].cashSales,
          qrIn: qrParts[i],
          sharedCosts: costParts[i],
        ),
    ],
  );
}

// ---------------------------------------------------------------------------
// Month conclusion

class PerItem {
  const PerItem({
    required this.price,
    required this.cost,
    required this.profit,
  });

  /// Totals ÷ number sold, each rounded to the nearest sen.
  static PerItem? of(int sales, int costs, int sold) => sold == 0
      ? null
      : PerItem(
          price: roundDiv(sales, sold),
          cost: roundDiv(costs, sold),
          profit: roundDiv(sales - costs, sold),
        );

  final int price;
  final int cost;
  final int profit;
}

class StallMonth {
  const StallMonth(this.days);

  /// Every day that counts: selling nights and days with costs.
  final List<NightResult> days;

  int _sum(int Function(NightResult) f) => days.fold(0, (a, d) => a + f(d));

  int get nights => days.where((d) => d.selling).length;
  int get cash => _sum((d) => d.cashSales);
  int get qr => _sum((d) => d.qrIn);
  int get sales => _sum((d) => d.sales);
  int get costs => _sum((d) => d.costs);
  int get profit => sales - costs;
  int get sold => _sum((d) => d.sold);
  int get fees => _sum((d) => d.fees);
  int get stock => _sum((d) => d.stockSen);
  int get goodsCost => _sum((d) => d.goodsCost);
  int get otherCosts => costs - stock - fees - goodsCost;
  int get untungDays => days.where((d) => d.profit > 0).length;
  int get rugiDays => days.where((d) => d.profit < 0).length;

  /// Earliest wins a tie.
  NightResult? get best =>
      days.isEmpty ? null : days.reduce((a, b) => b.profit > a.profit ? b : a);
  NightResult? get worst =>
      days.isEmpty ? null : days.reduce((a, b) => b.profit < a.profit ? b : a);

  int? get perNight => nights == 0 ? null : roundDiv(profit, nights);

  PerItem? get perItem => PerItem.of(sales, costs, sold);

  String get profitWorking => S.monthWorking(rm(sales), rm(costs));

  String? get perNightWorking => nights == 0
      ? null
      : S.perNightWorking(rm(profit), nights, untungDays, rugiDays);

  String get perItemWorking => S.eachMonthWorking(sold);
}

StallMonth stallMonth(Iterable<NightResult> nights) => StallMonth(
  nights.where((n) => n.counts).toList()
    ..sort((a, b) => a.date.compareTo(b.date)),
);

// ---------------------------------------------------------------------------
// Best spots

class SpotRank {
  const SpotRank({
    required this.placeId,
    required this.nights,
    required this.profit,
    required this.sold,
  });

  /// Null for stalls with no place set.
  final String? placeId;
  final int nights;
  final int profit;
  final int sold;

  /// Average profit a night = total profit at the place ÷ nights there.
  int get average => roundDiv(profit, nights);
  int get soldPerNight => roundDiv(sold, nights);
  String get working => S.spotWorking(rm(profit), nights);
}

/// Places by average profit a night, best first. One row per stall per night.
List<SpotRank> rankSpots(Iterable<NightResult> nights) {
  final order = <String?>[];
  final p = <String?, int>{}, n = <String?, int>{}, s = <String?, int>{};
  void add(String? place, int profit, int sold) {
    if (!p.containsKey(place)) order.add(place);
    p[place] = (p[place] ?? 0) + profit;
    n[place] = (n[place] ?? 0) + 1;
    s[place] = (s[place] ?? 0) + sold;
  }

  for (final night in nights.where((x) => x.counts)) {
    if (night.stalls.isEmpty) {
      add(null, night.profit, night.sold);
    } else {
      for (final st in night.stalls) {
        add(st.entry.placeId, st.profit, st.entry.sold);
      }
    }
  }
  final ranks = [
    for (final k in order)
      SpotRank(placeId: k, nights: n[k]!, profit: p[k]!, sold: s[k]!),
  ];
  final pos = {for (var i = 0; i < order.length; i++) order[i]: i};
  ranks.sort((a, b) {
    final c = b.average.compareTo(a.average);
    return c != 0 ? c : pos[a.placeId]!.compareTo(pos[b.placeId]!);
  });
  return ranks;
}

// ---------------------------------------------------------------------------
// Trend

class SalesTrend {
  const SalesTrend({required this.recent, required this.before});

  /// Sales in the 28 days up to today, and the 28 days before those.
  final int recent;
  final int before;

  /// Null when there were no sales in the 4 weeks before.
  int? get percent =>
      before == 0 ? null : roundDiv((recent - before) * 100, before);

  /// Facts only. Never advice or promises.
  String? get working {
    final pc = percent;
    if (pc == null) return null;
    final how = '(${rm(recent)} − ${rm(before)}) ÷ ${rm(before)}';
    return S.trendWorking(pc, how);
  }
}

SalesTrend salesTrend(Iterable<NightResult> nights, DateTime today) {
  final t = dayOf(today);
  final recentFrom = addDays(t, -27);
  final beforeFrom = addDays(t, -55);
  var recent = 0, before = 0;
  for (final n in nights) {
    if (n.date.isAfter(t) || n.date.isBefore(beforeFrom)) continue;
    if (n.date.isBefore(recentFrom)) {
      before += n.sales;
    } else {
      recent += n.sales;
    }
  }
  return SalesTrend(recent: recent, before: before);
}
