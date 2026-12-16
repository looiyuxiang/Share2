import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../money/dates.dart';
import '../../money/sen.dart';
import '../../money/spending.dart';
import '../common/fields.dart';
import '../money/money_book.dart';
import '../money/tx_widgets.dart';

/// The mark a day cell shows, so colour is never the only signal.
String moneyDayMark(DayColour c) => switch (c) {
  DayColour.salary => '\$',
  DayColour.normal => '•',
  DayColour.over => '!',
  DayColour.none => '',
};

/// What a day's numbers mean against the limit, with the working.
String dayVerdict(DayMoney d, int limit) {
  final fixed = d.fixed > 0 ? S.fixedLeftOut(rm(d.fixed)) : '';
  final v = d.spent;
  if (d.salary) return '${S.salaryDay}$fixed';
  if (v > limit) return '${S.overBy(rm(v - limit), rm(v), rm(limit))}$fixed';
  if (v > 0) return '${S.toSpare(rm(limit - v), rm(limit), rm(v))}$fixed';
  return '${S.noDailySpending}$fixed';
}

class MoneyCalendar extends ConsumerWidget {
  const MoneyCalendar({super.key, required this.month, required this.onShift});
  final DateTime month;
  final void Function(int) onShift;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookAsync = ref.watch(moneyBookProvider);
    final problem = loadProblem(bookAsync);
    if (problem != null) return problem;
    final book = bookAsync.value;
    if (book == null) return const Center(child: CircularProgressIndicator());
    final text = Theme.of(context).textTheme;
    final colours = Theme.of(context).extension<MoneyColors>()!;
    final y = month.year, m = month.month;
    final days = book.daysOf(month);
    final limit = book.limit;
    final count = <DayColour, int>{};
    for (final d in days.values) {
      final c = dayColour(d, limit.sen);
      count[c] = (count[c] ?? 0) + 1;
    }

    Widget legend(Color c, String name, int n, String means) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 4, right: 12),
            child: CircleAvatar(radius: 8, backgroundColor: c),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$name · ${S.days(n)}', style: text.titleSmall),
                Text(means, style: text.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );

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
                _Grid(
                  year: y,
                  month: m,
                  days: days,
                  limit: limit.sen,
                  today: book.today,
                ),
                const SizedBox(height: 8),
                const Working(S.moneyLegend),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                legend(
                  colours.untung,
                  S.greenDays,
                  count[DayColour.salary] ?? 0,
                  S.greenMeans(rm(book.settings.salaryThresholdSen)),
                ),
                legend(
                  AppColors.gold,
                  S.orangeDays,
                  count[DayColour.normal] ?? 0,
                  S.orangeMeans(rm(limit.sen)),
                ),
                legend(
                  colours.rugi,
                  S.redDays,
                  count[DayColour.over] ?? 0,
                  S.redMeans(rm(limit.sen)),
                ),
                const SizedBox(height: 8),
                Working(
                  '${S.limitIs(rm(limit.sen), limit.working)} '
                  '${S.fixedNotCounted}',
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => context.push('/me/money'),
                    child: const Text(S.change),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

Color? dayFill(DayColour c, MoneyColors colours) => switch (c) {
  DayColour.salary => colours.untung.withValues(alpha: 0.22),
  DayColour.normal => AppColors.gold.withValues(alpha: 0.25),
  DayColour.over => colours.rugi.withValues(alpha: 0.22),
  DayColour.none => null,
};

class _Grid extends StatelessWidget {
  const _Grid({
    required this.year,
    required this.month,
    required this.days,
    required this.limit,
    required this.today,
  });
  final int year;
  final int month;
  final Map<DateTime, DayMoney> days;
  final int limit;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final colours = Theme.of(context).extension<MoneyColors>()!;
    final first = DateTime.utc(year, month).weekday - 1; // Monday first
    final n = daysInMonth(year, month);
    final cells = <Widget>[
      for (var i = 0; i < first; i++) const SizedBox.shrink(),
      for (var d = 1; d <= n; d++) _cell(context, colours, day(year, month, d)),
    ];
    while (cells.length % 7 != 0) {
      cells.add(const SizedBox.shrink());
    }
    const heads = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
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
    final money = days[d];
    final colour = dayColour(money, limit);
    final label = StringBuffer(dayLabel(d));
    if (money != null) {
      label.write(', spent ${rm(money.spent)}');
      switch (colour) {
        case DayColour.salary:
          label.write(', ${S.salaryDay}');
        case DayColour.over:
          label.write(', ${S.redMeans(rm(limit))}');
        case DayColour.normal || DayColour.none:
          break;
      }
    }
    return Padding(
      padding: const EdgeInsets.all(2),
      child: Semantics(
        button: true,
        label: label.toString(),
        excludeSemantics: true,
        child: Material(
          color: dayFill(colour, c) ?? Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: d == today
                ? const BorderSide(color: AppColors.gold, width: 2)
                : BorderSide.none,
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => showMoneyDay(context, d, money, limit),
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
                      moneyDayMark(colour),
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

/// A day's money in and out, what it means against the limit, and its rows.
Future<void> showMoneyDay(
  BuildContext context,
  DateTime d,
  DayMoney? money,
  int limit,
) => showFormSheet(context, (ctx) {
  final text = Theme.of(ctx).textTheme;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(dayLabel(d, year: true), style: text.titleLarge),
      const SizedBox(height: 8),
      if (money == null)
        const Text(S.noTxDay)
      else ...[
        LabelValue(S.moneyIn, rm(money.moneyIn)),
        LabelValue(S.moneyOut, rm(money.moneyOut)),
        const SizedBox(height: 4),
        Working(dayVerdict(money, limit)),
        const SizedBox(height: 8),
        for (final t in money.txs)
          AmountTile(
            leading: Icon(categoryIcon(t.category)),
            title: t.description,
            subtitle: [
              t.category.label,
              if (t.leftOut) S.leftOut,
            ].join(' · '),
            amount: signedAmount(t.sen, t.dir),
            faded: !t.counts,
          ),
      ],
      const SizedBox(height: 8),
      TextButton(
        onPressed: () => Navigator.of(ctx).pop(),
        child: const Text(S.close),
      ),
    ],
  );
});
