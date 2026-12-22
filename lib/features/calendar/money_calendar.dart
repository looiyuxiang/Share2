import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../money/sen.dart';
import '../../money/spending.dart';
import '../common/bottom_action.dart';
import '../common/fields.dart';
import '../money/money_book.dart';
import '../money/tx_widgets.dart';
import 'calendar_screen.dart';
import 'month_grid.dart';

/// The mark a day cell shows, so colour is never the only signal.
String moneyDayMark(DayColour c) => switch (c) {
  DayColour.salary => '+',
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

/// Your own month: what you spent, and one sign for each day.
AsyncValue<MonthView> moneyMonthView(
  BuildContext context,
  WidgetRef ref,
  DateTime month,
  DateTime? picked,
  ValueChanged<DateTime> onPick,
) {
  final colours = Theme.of(context).extension<MoneyColors>()!;
  return ref.watch(moneyBookProvider).whenData((book) {
    final days = book.daysOf(month);
    final limit = book.limit.sen;
    final t = book.totalsOf(month);
    final day =
        picked ??
        days.keys.fold<DateTime?>(
          null,
          (a, d) => a == null || d.isAfter(a) ? d : a,
        );

    DayLook look(DateTime d) {
      final money = days[d];
      final colour = dayColour(money, limit);
      return DayLook(
        fill: dayFill(colour, colours),
        sign: moneyDayMark(colour),
        say: [
          dayLabel(d),
          if (money != null) S.spentAmount(rm(money.spent)),
          if (colour == DayColour.salary) S.salaryDay,
          if (colour == DayColour.over) S.redMeans(rm(limit)),
        ].join(', '),
      );
    }

    final money = days[day];
    return MonthView(
      total: BigAmount(
        label: S.spent,
        amount: rm(t.moneyOut),
        working: t.moneyIn > 0 ? t.working : null,
      ),
      grid: MonthGrid(
        month: month,
        today: book.today,
        picked: day,
        look: look,
        onPick: onPick,
      ),
      legend: S.moneyLegend,
      more: TextButton(
        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
        onPressed: () => showFormSheet<void>(
          context,
          (_) => _Colours(book: book, days: days.values, outer: context),
        ),
        child: Text(S.colourMeaning),
      ),
      day: day == null
          ? DayCard(title: S.tapADay, onTap: null)
          : DayCard(
              title: dayLabel(day),
              amount: money == null || money.moneyOut == 0
                  ? null
                  : S.outAmount(rm(money.moneyOut)),
              note: money == null ? S.noTxDay : dayVerdict(money, limit),
              onTap: money == null
                  ? null
                  : () => showMoneyDay(context, day, money, limit),
            ),
    );
  });
}

/// What green, orange and red mean, how many days of each, and the limit
/// with its working.
class _Colours extends StatelessWidget {
  const _Colours({required this.book, required this.days, required this.outer});
  final MoneyBook book;
  final Iterable<DayMoney> days;
  final BuildContext outer;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colours = Theme.of(context).extension<MoneyColors>()!;
    final limit = book.limit;
    int count(DayColour c) =>
        days.where((d) => dayColour(d, limit.sen) == c).length;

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
        Text(S.colourMeaning, style: text.titleLarge),
        const SizedBox(height: 12),
        legend(
          colours.untung,
          S.greenDays,
          count(DayColour.salary),
          S.greenMeans(rm(book.settings.salaryThresholdSen)),
        ),
        legend(
          AppColors.gold,
          S.orangeDays,
          count(DayColour.normal),
          S.orangeMeans(rm(limit.sen)),
        ),
        legend(
          colours.rugi,
          S.redDays,
          count(DayColour.over),
          S.redMeans(rm(limit.sen)),
        ),
        const SizedBox(height: 8),
        Working(
          '${S.limitIs(rm(limit.sen), limit.working)} ${S.fixedNotCounted}',
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          style: bigOutlined(context),
          onPressed: () {
            Navigator.of(context).pop();
            outer.push('/me/money');
          },
          child: Text(S.change),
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
        Text(S.noTxDay)
      else ...[
        LabelValue(S.moneyIn, rm(money.moneyIn)),
        LabelValue(S.moneyOut, rm(money.moneyOut)),
        const SizedBox(height: 4),
        Working(dayVerdict(money, limit)),
        const SizedBox(height: 8),
        for (final t in money.txs)
          AmountTile(
            leading: Icon(categoryIcon(t.category)),
            title: txName(t),
            subtitle: [
              if (t.description.isNotEmpty) t.category.label,
              if (t.leftOut) S.leftOut,
            ].join(' · '),
            amount: signedAmount(t.sen, t.dir),
            faded: !t.counts,
          ),
      ],
      const SizedBox(height: 8),
      TextButton(
        onPressed: () => Navigator.of(ctx).pop(),
        child: Text(S.close),
      ),
    ],
  );
});
