import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/strings.dart';
import '../../data/database.dart';
import '../../data/stall_repo.dart';
import '../../money/dates.dart';
import '../../money/jadual.dart';
import '../../money/stall.dart';
import '../../money/tng_fee.dart';

export '../../data/qr_rules.dart';

import '../../data/qr_rules.dart';

/// Stall reminds you to back up after this many nights without one: about
/// a week of a busy seller's records.
const backupReminderNights = 5;

/// All stall nights worked out from the saved rows.
class StallBook {
  StallBook._(
    this.snap,
    this.nights,
    this.rows,
    this.spread,
    this._qr,
    this._buys,
    this._selling,
  );

  final StallSnapshot snap;

  /// Every night with a stall, business QR money or a rest-day mark.
  final Map<DateTime, NightResult> nights;

  /// The stall rows of each night, in the same order as NightResult.stalls
  /// (rows on a rest night are kept here but not counted).
  final Map<DateTime, List<Stall>> rows;
  final StockSpread spread;
  final Map<DateTime, NightQr> _qr;
  final List<StockBuy> _buys;
  final List<DateTime> _selling;

  factory StallBook.from(StallSnapshot snap) {
    final rows = <DateTime, List<Stall>>{};
    for (final s in snap.stalls) {
      (rows[parseNightKey(s.night)] ??= []).add(s);
    }
    final payments = <DateTime, int>{}, count = <DateTime, int>{};
    final qrOut = <DateTime, int>{};
    for (final q in snap.qr.where(isBusiness)) {
      final d = parseNightKey(q.night);
      final m = q.moneyIn ? payments : qrOut;
      m[d] = (m[d] ?? 0) + q.sen;
      if (q.moneyIn) count[d] = (count[d] ?? 0) + 1;
    }
    final resting = {for (final k in snap.restingNights) parseNightKey(k)};
    // A typed total is one of the stall's numbers: a rest day hides it too.
    final totals = {
      for (final e in snap.qrTotals.entries)
        if (!snap.restingNights.contains(e.key)) parseNightKey(e.key): e.value,
    };
    final qrIn = {
      for (final d in {...payments.keys, ...totals.keys})
        d: NightQr(
          total: totals[d],
          payments: payments[d] ?? 0,
          count: count[d] ?? 0,
        ),
    };
    final keys = {...rows.keys, ...qrIn.keys, ...qrOut.keys, ...resting};

    NightResult calc(DateTime d, [List<StockCharge> stock = const []]) =>
        calcNight(
          date: d,
          stalls: [for (final s in rows[d] ?? const <Stall>[]) entryOf(s)],
          qrIn: qrIn[d]?.sen ?? 0,
          qrOut: qrOut[d] ?? 0,
          stock: stock,
          resting: resting.contains(d),
        );

    final selling = [
      for (final d in keys)
        if (calc(d).selling) d,
    ];
    final buys = [
      for (final s in snap.stock)
        StockBuy(
          id: '${s.id}',
          name: s.name,
          date: parseNightKey(s.bought),
          cost: s.costSen,
          nights: s.nights,
        ),
    ];
    final spread = spreadStock(buys, selling);

    return StallBook._(
      snap,
      {for (final d in keys) d: calc(d, spread.on(d))},
      rows,
      spread,
      qrIn,
      buys,
      selling,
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
    goodsCost: s.goodsCostSen,
    feeFromBox: s.feeFromBox,
  );

  /// Stalls started but not packed up, oldest first. They stay on Tonight
  /// past midnight until packed up.
  List<Stall> get openStalls =>
      snap.stalls.where((s) => s.floatEndSen == null).toList();

  /// Packed up nights after the last backup (all of them when there is none).
  /// The sample stall doesn't count.
  int nightsSinceBackup(DateTime? last) {
    final from = last == null ? '' : nightKey(nightDateFor(last));
    return {
      for (final s in snap.stalls)
        if (!s.sample && s.floatEndSen != null && s.night.compareTo(from) > 0)
          s.night,
    }.length;
  }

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

  /// The night's QR money in: the typed total or the single payments.
  NightQr qrIn(DateTime night) => _qr[night] ?? const NightQr();

  /// The TNG answer for [night]: as given before, else the same as the last
  /// night answered. "Part of it" is a new amount every night, so then there
  /// is none.
  TngAnswer? tngGuess(DateTime night) {
    final key = nightKey(night);
    if (snap.tng[key] case final answer?) return answer;
    final before = snap.tng.keys.where((k) => k.compareTo(key) < 0).toList()
      ..sort();
    final last = snap.tng[before.lastOrNull];
    return last?.part == TngPart.part ? null : last;
  }

  /// TNG merchant money in one calendar month. A night counts in the month it
  /// started.
  TngMonth tngMonth(int y, int m) {
    var collected = 0;
    final notMarked = <DateTime, int>{};
    for (final d in _qr.keys.toList()..sort()) {
      final sen = qrIn(d).sen;
      if (d.year != y || d.month != m || sen == 0) continue;
      final answer = snap.tng[nightKey(d)];
      if (answer != null) {
        collected += answer.of(sen);
      } else if (rows.containsKey(d)) {
        // Only a night with a stall can be marked.
        notMarked[d] = sen;
      }
    }
    return TngMonth(
      month: DateTime(y, m),
      collected: collected,
      notMarked: notMarked,
    );
  }

  Stall? stall(int id) {
    for (final s in snap.stalls) {
      if (s.id == id) return s;
    }
    return null;
  }

  /// What a new stall on [night] most likely needs, so the seller only taps
  /// Start. The place: where they last sold on this weekday, else where they
  /// last sold, else the first on the list. A place already used that night
  /// comes up again only when there is no other. The starting cash: the same as last time, null if never typed.
  ({Place? place, int? floatSen}) startGuess(DateTime night) {
    final key = nightKey(night);
    final used = {
      for (final s in snap.stalls)
        if (s.night == key) s.placeId,
    };
    final all = snap.activePlaces;
    final unused = all.where((p) => !used.contains(p.id));
    final free = {for (final p in unused.isEmpty ? all : unused) p.id: p};
    // A place on the weekly schedule for this night comes first.
    final scheduled = snap.placesOn(night).where((p) => free.containsKey(p.id));
    if (scheduled.isNotEmpty) {
      final before = [
        for (final s in snap.stalls.reversed)
          if (s.night.compareTo(key) <= 0) s,
      ];
      return (
        place: scheduled.first,
        floatSen: before.firstOrNull?.floatStartSen,
      );
    }
    final before = [
      for (final s in snap.stalls.reversed)
        if (s.night.compareTo(key) <= 0) s,
    ];
    final went = before.where((s) => free.containsKey(s.placeId));
    final sameDay = went.where(
      (s) => parseNightKey(s.night).weekday == night.weekday,
    );
    final last = sameDay.firstOrNull ?? went.firstOrNull;
    return (
      place: free[last?.placeId] ?? free.values.firstOrNull,
      floatSen: before.firstOrNull?.floatStartSen,
    );
  }

  /// Bought stock counted on [night], also while it is not packed up yet, so
  /// the seller can leave it out of tonight's goods.
  int stockOn(DateTime night) => spreadStock(_buys, {
    ..._selling,
    night,
  }).on(night).fold(0, (a, c) => a + c.sen);

  /// Stalls packed up before [s], the same place first, newest first.
  Iterable<Stall> _packedBefore(Stall s) {
    final all = snap.stalls.reversed.where(
      (x) =>
          x.id != s.id &&
          x.floatEndSen != null &&
          x.night.compareTo(s.night) <= 0,
    );
    return [
      ...all.where((x) => x.placeId == s.placeId),
      ...all.where((x) => x.placeId != s.placeId),
    ];
  }

  /// Whether the fee of [s] was most likely paid from the box: as answered
  /// before, else as last time there was a fee.
  bool feeFromBoxGuess(Stall s) => s.floatEndSen != null
      ? s.feeFromBox
      : _packedBefore(s).where((x) => x.feeSen > 0).firstOrNull?.feeFromBox ??
            false;

  /// What the goods cost last time, to compare with. Null if never typed.
  int? lastGoodsCost(Stall s) => _packedBefore(
    s,
  ).where((x) => x.goodsCostSen > 0).firstOrNull?.goodsCostSen;

  /// "Taman Melati · Adik": the place, and who runs it when it is not you.
  String stallName(Stall s) {
    final name = [
      placeName(s.placeId?.toString()),
      s.runBy,
    ].where((x) => x.isNotEmpty).join(' · ');
    return name.isEmpty ? S.tabStall : name;
  }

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
