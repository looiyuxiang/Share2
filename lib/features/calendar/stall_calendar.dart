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

class StallCalendar extends ConsumerWidget {
  const StallCalendar({super.key, required this.month, required this.onShift});
  final DateTime month;
  final void Function(int) onShift;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookAsync = ref.watch(stallBookProvider);
    final problem = loadProblem(bookAsync);
    if (problem != null) return problem;
    final book = bookAsync.value;
    if (book == null) return const Center(child: CircularProgressIndicator());
    final today = nightDateFor(ref.watch(clockProvider)());
    final text = Theme.of(context).textTheme;
    final y = month.year, m = month.month;
    final summary = stallMonth(book.inMonth(y, m));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: S.prevMonth,
              icon: const Icon(Icons.chevron_left),
              onPressed: () => onShift(-1),
            ),
            Expanded(
              child: Text(
                monthLabel(y, m),
                textAlign: TextAlign.center,
                style: text.titleLarge,
              ),
            ),
            IconButton(
              tooltip: S.nextMonth,
              icon: const Icon(Icons.chevron_right),
              onPressed: () => onShift(1),
            ),
          ],
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                _Grid(book: book, year: y, month: m, today: today),
                const SizedBox(height: 8),
                Working(S.calendarLegend),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(S.monthConclusion, style: text.headlineSmall),
        const SizedBox(height: 8),
        _Conclusion(book: book, m: summary),
      ],
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({
    required this.book,
    required this.year,
    required this.month,
    required this.today,
  });
  final StallBook book;
  final int year;
  final int month;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final colours = Theme.of(context).extension<MoneyColors>()!;
    final first = DateTime.utc(year, month).weekday - 1; // Monday first
    final days = daysInMonth(year, month);
    final cells = <Widget>[
      for (var i = 0; i < first; i++) const SizedBox.shrink(),
      for (var d = 1; d <= days; d++)
        _cell(context, colours, day(year, month, d)),
    ];
    while (cells.length % 7 != 0) {
      cells.add(const SizedBox.shrink());
    }
    final heads = S.weekdayHeads;
    return Column(
      children: [
        Row(
          children: [
            for (final h in heads)
              Expanded(
                child: ExcludeSemantics(
                  child: Center(
                    child: Text(
                      h,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        for (var r = 0; r < cells.length; r += 7)
          Row(
            children: [
              for (final c in cells.sublist(r, r + 7))
                Expanded(child: AspectRatio(aspectRatio: 0.9, child: c)),
            ],
          ),
      ],
    );
  }

  Widget _cell(BuildContext context, MoneyColors c, DateTime d) {
    final n = book.night(d);
    final mark = stallDayMark(
      n,
      resting: book.isResting(d),
      upcomingOnJadual: !d.isBefore(today) && book.snap.placesOn(d).isNotEmpty,
    );
    final (Color? bg, String sign) = switch (mark) {
      StallDayMark.untung => (c.untung.withValues(alpha: 0.22), '+'),
      StallDayMark.rugi => (c.rugi.withValues(alpha: 0.22), '−'),
      StallDayMark.even => (c.mute.withValues(alpha: 0.15), '0'),
      StallDayMark.rest => (c.mute.withValues(alpha: 0.22), '–'),
      StallDayMark.jadual => (null, '•'),
      StallDayMark.none => (null, ''),
    };
    final label = StringBuffer(dayLabel(d));
    if (n != null && n.counts) label.write(', ${profitText(n.profit)}');
    if (mark == StallDayMark.rest) label.write(', ${book.restLabel(d)}');
    if (mark == StallDayMark.jadual) {
      label.write(
        ', ${S.tonightOnJadual(book.snap.placesOn(d).map((p) => p.name).join(', '))}',
      );
    }
    final isToday = d == today;

    return Padding(
      padding: const EdgeInsets.all(2),
      child: Semantics(
        button: true,
        label: label.toString(),
        excludeSemantics: true,
        child: Material(
          color: bg ?? Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: isToday
                ? const BorderSide(color: AppColors.gold, width: 2)
                : BorderSide.none,
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => context.push('/calendar/night/${nightKey(d)}'),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${d.day}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      sign,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Conclusion extends StatefulWidget {
  const _Conclusion({required this.book, required this.m});
  final StallBook book;
  final StallMonth m;

  @override
  State<_Conclusion> createState() => _ConclusionState();
}

class _ConclusionState extends State<_Conclusion> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final m = widget.m;
    final text = Theme.of(context).textTheme;
    if (m.days.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(S.noNightsInMonth),
        ),
      );
    }
    Widget row(String label, String value, {Color? colour, TextStyle? style}) =>
        SizedBox(
          width: double.infinity,
          child: LabelValue(label, value, colour: colour, style: style),
        );
    final per = m.perItem;
    String nightOf(NightResult n) {
      final places = n.stalls
          .map((s) => widget.book.placeName(s.entry.placeId))
          .where((p) => p.isNotEmpty)
          .join(' + ');
      final date = dayLabel(n.date);
      final when = places.isEmpty ? date : S.dateAtPlaces(date, places);
      return '$when, ${profitText(n.profit)}';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              m.profit > 0
                  ? S.stallMadeMoney
                  : m.profit < 0
                  ? S.stallLostMoney
                  : S.stallBrokeEven,
              style: text.titleMedium,
            ),
            const SizedBox(height: 12),
            row(
              S.profitLabel,
              rm(m.profit, sign: true),
              colour: profitColour(context, m.profit),
              style: text.titleLarge,
            ),
            Working(m.profitWorking),
            if (m.perNight != null) ...[
              const SizedBox(height: 8),
              row(S.perNight, rm(m.perNight!), style: text.titleMedium),
              Working(m.perNightWorking!),
            ],
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => setState(() => _open = !_open),
              icon: Icon(_open ? Icons.expand_less : Icons.expand_more),
              label: Text(S.fullBreakdown),
            ),
            if (_open) ...[
              row(S.cashSalesLabel, rm(m.cash)),
              row(S.qrSalesLabel, rm(m.qr)),
              if (m.goodsCost != 0) row(S.goodsCost, rm(m.goodsCost)),
              row(S.stockUsed, rm(m.stock)),
              row(S.stallFees, rm(m.fees)),
              row(S.otherCosts, rm(m.otherCosts)),
              if (per != null) ...[
                const Divider(height: 20),
                row(S.soldItems, '${m.sold}'),
                row(S.avgPrice, rm(per.price)),
                row(S.costEach, rm(per.cost)),
                row(S.profitEach, rm(per.profit)),
                Working(m.perItemWorking),
              ],
              const Divider(height: 20),
              Text('${S.bestNight}: ${nightOf(m.best!)}'),
              Text('${S.worstNight}: ${nightOf(m.worst!)}'),
            ],
            const SizedBox(height: 12),
            Working(S.beforeYourTime),
          ],
        ),
      ),
    );
  }
}
