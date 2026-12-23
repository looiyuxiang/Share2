import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../data/stall_repo.dart';
import '../../money/dates.dart';
import '../../money/sen.dart';
import '../../money/stall.dart';
import '../common/fields.dart';
import '../stall/stall_book.dart';
import 'calendar_screen.dart';
import 'month_grid.dart';

/// The mark a day cell shows, so colour is never the only signal:
/// + untung, − rugi, – rest day.
/// • a coming night on your jadual.
enum StallDayMark { none, untung, rugi, even, rest, jadual }

StallDayMark stallDayMark(
  NightResult? n, {
  required bool resting,
  bool upcomingOnJadual = false,
}) {
  if (resting && (n == null || !n.counts)) return StallDayMark.rest;
  if (n == null || !n.counts) {
    return upcomingOnJadual ? StallDayMark.jadual : StallDayMark.none;
  }
  if (n.profit > 0) return StallDayMark.untung;
  if (n.profit < 0) return StallDayMark.rugi;
  return StallDayMark.even;
}

/// The stall's month: profit or loss, and one sign for each night.
AsyncValue<MonthView> stallMonthView(
  BuildContext context,
  WidgetRef ref,
  DateTime month,
  DateTime? picked,
  ValueChanged<DateTime> onPick,
) {
  final colours = Theme.of(context).extension<MoneyColors>()!;
  final today = nightDateFor(ref.watch(clockProvider)());
  return ref.watch(stallBookProvider).whenData((book) {
    final m = stallMonth(book.inMonth(month.year, month.month));
    final day = picked ?? m.days.lastOrNull?.date;

    String places(DateTime d) =>
        book.snap.placesOn(d).map((p) => p.name).join(', ');

    StallDayMark markOf(DateTime d) => stallDayMark(
      book.night(d),
      resting: book.isResting(d),
      upcomingOnJadual: !d.isBefore(today) && book.snap.placesOn(d).isNotEmpty,
    );

    /// What happened, in words: profit, rest day, or a coming selling day.
    String? wordsFor(DateTime d) => switch (markOf(d)) {
      StallDayMark.untung ||
      StallDayMark.rugi ||
      StallDayMark.even => profitText(book.night(d)!.profit),
      StallDayMark.rest => book.restLabel(d),
      StallDayMark.jadual => '${S.sellingDay}: ${places(d)}',
      StallDayMark.none => null,
    };

    DayLook look(DateTime d) {
      final (Color? fill, String sign) = switch (markOf(d)) {
        StallDayMark.untung => (colours.untung.withValues(alpha: 0.22), '+'),
        StallDayMark.rugi => (colours.rugi.withValues(alpha: 0.22), '−'),
        StallDayMark.even => (colours.mute.withValues(alpha: 0.15), '0'),
        StallDayMark.rest => (colours.mute.withValues(alpha: 0.22), '–'),
        StallDayMark.jadual => (null, '•'),
        StallDayMark.none => (null, ''),
      };
      return DayLook(
        fill: fill,
        sign: sign,
        say: [dayLabel(d), ?wordsFor(d)].join(', '),
      );
    }

    DayCard card() {
      if (day == null) return DayCard(title: S.tapADay, onTap: null);
      final n = book.night(day);
      final counts = n != null && n.counts;
      final where = n == null ? '' : nightPlaces(book, n);
      return DayCard(
        title: dayLabel(day),
        amount: counts ? profitText(n.profit) : null,
        colour: counts ? profitColour(context, n.profit) : null,
        note: counts && !book.isResting(day)
            ? (where.isEmpty ? S.tapForWorking : where)
            : n != null && n.stalls.isNotEmpty && !book.isResting(day)
            ? S.notPackedUp
            : wordsFor(day) ?? S.nothingThisNight,
        onTap: () => context.push('/calendar/night/${nightKey(day)}'),
      );
    }

    return MonthView(
      total: m.days.isEmpty
          ? Text(
              S.noNightsInMonth,
              style: Theme.of(context).textTheme.bodyLarge,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BigAmount(
                  label: untungRugi(m.profit),
                  amount: rm(m.profit.abs()),
                  working: m.profitWorking,
                  colour: profitColour(context, m.profit),
                ),
              ],
            ),
      grid: MonthGrid(
        month: month,
        today: today,
        picked: day,
        look: look,
        onPick: onPick,
      ),
      legend: S.calendarLegend,
      more: TextButton(
        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
        onPressed: m.days.isEmpty
            ? null
            : () => showFormSheet<void>(
                context,
                (_) => _Conclusion(book: book, m: m),
              ),
        child: Text(S.fullBreakdown),
      ),
      day: card(),
    );
  });
}

/// "PM Taman Melati + PM Setapak"
String nightPlaces(StallBook book, NightResult n) => n.stalls
    .map((s) => book.placeName(s.entry.placeId))
    .where((p) => p.isNotEmpty)
    .join(' + ');

/// How the month went, all of it.
class _Conclusion extends StatelessWidget {
  const _Conclusion({required this.book, required this.m});
  final StallBook book;
  final StallMonth m;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final per = m.perItem;
    String nightOf(NightResult n) {
      final places = nightPlaces(book, n);
      final date = dayLabel(n.date);
      final when = places.isEmpty ? date : S.dateAtPlaces(date, places);
      return '$when, ${profitText(n.profit)}';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(S.monthConclusion, style: text.titleLarge),
        const SizedBox(height: 4),
        Text(
          m.profit > 0
              ? S.stallMadeMoney
              : m.profit < 0
              ? S.stallLostMoney
              : S.stallBrokeEven,
          style: text.bodyLarge,
        ),
        const SizedBox(height: 12),
        LabelValue(
          S.profitLabel,
          rm(m.profit, sign: true),
          colour: profitColour(context, m.profit),
          style: text.titleLarge,
        ),
        Working(m.profitWorking),
        if (m.perNight != null) ...[
          const SizedBox(height: 8),
          LabelValue(S.perNight, rm(m.perNight!), style: text.titleMedium),
          Working(m.perNightWorking!),
        ],
        const Divider(height: 20),
        LabelValue(S.cashSalesLabel, rm(m.cash)),
        LabelValue(S.qrSalesLabel, rm(m.qr)),
        if (m.goodsCost != 0) LabelValue(S.goodsCost, rm(m.goodsCost)),
        LabelValue(S.stockUsed, rm(m.stock)),
        LabelValue(S.stallFees, rm(m.fees)),
        LabelValue(S.otherCosts, rm(m.otherCosts)),
        if (per != null) ...[
          const Divider(height: 20),
          LabelValue(S.soldItems, '${m.sold}'),
          LabelValue(S.avgPrice, rm(per.price)),
          LabelValue(S.costEach, rm(per.cost)),
          LabelValue(S.profitEach, rm(per.profit)),
          Working(m.perItemWorking),
        ],
        const Divider(height: 20),
        Text('${S.bestNight}: ${nightOf(m.best!)}'),
        Text('${S.worstNight}: ${nightOf(m.worst!)}'),
        const SizedBox(height: 12),
        Working(S.beforeYourTime),
      ],
    );
  }
}
