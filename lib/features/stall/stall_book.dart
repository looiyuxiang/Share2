import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/strings.dart';
import '../../data/database.dart';
import '../../data/stall_repo.dart';
import '../../money/dates.dart';
import '../../money/jadual.dart';
import '../../money/stall.dart';

export '../../data/qr_rules.dart';

import '../../data/qr_rules.dart';

/// All stall nights worked out from the saved rows.
class StallBook {
  StallBook._(this.snap, this.nights, this.rows, this.spread);

  final StallSnapshot snap;

  /// Every night with a stall, business QR money or a rest-day mark.
  final Map<DateTime, NightResult> nights;

  /// The stall rows of each night, in the same order as NightResult.stalls
  /// (rows on a rest night are kept here but not counted).
  final Map<DateTime, List<Stall>> rows;
  final StockSpread spread;

  factory StallBook.from(StallSnapshot snap) {
    final rows = <DateTime, List<Stall>>{};
    for (final s in snap.stalls) {
      (rows[parseNightKey(s.night)] ??= []).add(s);
    }
    final qrIn = <DateTime, int>{}, qrOut = <DateTime, int>{};
    for (final q in snap.qr.where(isBusiness)) {
      final d = parseNightKey(q.night);
      final m = q.moneyIn ? qrIn : qrOut;
      m[d] = (m[d] ?? 0) + q.sen;
    }
    final resting = {for (final k in snap.restingNights) parseNightKey(k)};
    final keys = {...rows.keys, ...qrIn.keys, ...qrOut.keys, ...resting};

    NightResult calc(DateTime d, [List<StockCharge> stock = const []]) =>
        calcNight(
          date: d,
          stalls: [for (final s in rows[d] ?? const <Stall>[]) entryOf(s)],
          qrIn: qrIn[d] ?? 0,
          qrOut: qrOut[d] ?? 0,
          stock: stock,
          resting: resting.contains(d),
        );

    final selling = [
      for (final d in keys)
        if (calc(d).selling) d,
    ];
    final spread = spreadStock([
      for (final s in snap.stock)
        StockBuy(
          id: '${s.id}',
          name: s.name,
          date: parseNightKey(s.bought),
          cost: s.costSen,
          nights: s.nights,
        ),
    ], selling);

    return StallBook._(
      snap,
      {for (final d in keys) d: calc(d, spread.on(d))},
      rows,
      spread,
    );
  }

  static StallEntry entryOf(Stall s) => StallEntry(
    placeId: s.placeId?.toString(),
    runBy: s.runBy,
    floatStart: s.floatStartSen,
    floatEnd: s.floatEndSen,
    sold: s.sold,
    fee: s.feeSen,
    cashForSupplies: s.cashForSuppliesSen,
    cashTaken: s.cashTakenSen,
  );

  /// Stalls started but not packed up, oldest first. They stay on Tonight
  /// past midnight until packed up.
  List<Stall> get openStalls =>
      snap.stalls.where((s) => s.floatEndSen == null).toList();

  NightResult? night(DateTime d) => nights[d];

  bool isResting(DateTime d) => snap.restingNights.contains(nightKey(d));

  /// 'Rest day', or 'Rest day: hujan' when a reason was given.
  String restLabel(DateTime d) => switch (snap.restReason(d)) {
    RestReason.hujan => S.restHujan,
    RestReason.takBuka => S.restTakBuka,
    RestReason.none => S.restDay,
  };

  List<NightResult> inMonth(int y, int m) =>
      nights.values.where((n) => n.date.year == y && n.date.month == m).toList()
        ..sort((a, b) => a.date.compareTo(b.date));

  /// Nights that count, newest first.
  List<NightResult> get recent =>
      nights.values.where((n) => n.counts).toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  List<QrPayment> toCheck([DateTime? night]) => snap.qr
      .where(
        (q) => needsCheck(q) && (night == null || q.night == nightKey(night)),
      )
      .toList();

  List<QrPayment> qrOn(DateTime night) =>
      snap.qr.where((q) => q.night == nightKey(night)).toList();

  String placeName(String? placeId) =>
      snap.place(placeId == null ? null : int.tryParse(placeId))?.name ?? '';

  /// Stock not used up yet, newest first.
  List<StockRow> get stockInUse =>
      snap.stock
          .where((s) => (spread.nightsUsed['${s.id}'] ?? 0) < s.nights)
          .toList()
        ..sort((a, b) => b.bought.compareTo(a.bought));
}

final stallBookProvider = Provider<AsyncValue<StallBook>>(
  (ref) => ref.watch(stallSnapshotProvider).whenData(StallBook.from),
);
