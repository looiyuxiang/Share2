import 'package:flutter/material.dart';

import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../money/dates.dart';

/// How one day looks: a colour, and a sign so colour is never the only
/// signal. [say] is the same in words, for screen readers.
class DayLook {
  const DayLook({this.fill, this.sign = '', required this.say});
  final Color? fill;
  final String sign;
  final String say;
}

/// One month, Monday first. Each day is a button.
class MonthGrid extends StatelessWidget {
  const MonthGrid({
    super.key,
    required this.month,
    required this.today,
    required this.picked,
    required this.look,
    required this.onPick,
  });
  final DateTime month;
  final DateTime today;
  final DateTime? picked;
  final DayLook Function(DateTime day) look;
  final ValueChanged<DateTime> onPick;

  @override
  Widget build(BuildContext context) {
    final y = month.year, m = month.month;
    final cells = <Widget>[
      for (var i = 1; i < DateTime.utc(y, m).weekday; i++) const SizedBox(),
      for (var d = 1; d <= daysInMonth(y, m); d++) _cell(context, day(y, m, d)),
    ];
    while (cells.length % 7 != 0) {
      cells.add(const SizedBox());
    }
    return Column(
      children: [
        Row(
          children: [
            for (final h in S.weekdayHeads)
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
                Expanded(child: SizedBox(height: 50, child: c)),
            ],
          ),
      ],
    );
  }

  Widget _cell(BuildContext context, DateTime d) {
    final l = look(d);
    final isPicked = d == picked;
    // The whole square takes the tap, also the thin space around the colour.
    return Semantics(
      button: true,
      selected: isPicked,
      label: l.say,
      excludeSemantics: true,
      onTap: () => onPick(d),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onPick(d),
        child: Container(
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: l.fill,
            borderRadius: BorderRadius.circular(10),
            border: isPicked
                ? Border.all(
                    color: Theme.of(context).colorScheme.onSurface,
                    width: 3,
                  )
                : d == today
                ? Border.all(color: AppColors.gold, width: 2)
                : null,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${d.day}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    l.sign,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The day tapped, always under the month: what happened, and one more tap
/// to open it.
class DayCard extends StatelessWidget {
  const DayCard({
    super.key,
    required this.title,
    this.note,
    this.amount,
    this.colour,
    required this.onTap,
  });
  final String title;
  final String? note;
  final String? amount;
  final Color? colour;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Wrap(
                        spacing: 12,
                        children: [
                          Text(title, style: text.titleMedium),
                          if (amount != null)
                            Text(
                              amount!,
                              style: text.titleMedium?.copyWith(color: colour),
                            ),
                        ],
                      ),
                      if (note != null)
                        Text(
                          note!,
                          style: text.bodyMedium?.copyWith(
                            color: Theme.of(
                              context,
                            ).extension<MoneyColors>()!.mute,
                          ),
                        ),
                    ],
                  ),
                ),
                if (onTap != null) const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
