import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/strings.dart';
import '../../data/stall_repo.dart';
import '../../money/dates.dart';
import '../common/bottom_action.dart';
import '../common/fields.dart';
import 'money_calendar.dart';
import 'month_grid.dart';
import 'stall_calendar.dart';

enum CalendarView { stall, money }

/// What a calendar shows for the month and the day tapped.
class MonthView {
  const MonthView({
    required this.total,
    required this.grid,
    required this.legend,
    required this.more,
    required this.day,
  });

  /// The month's one number, with its working.
  final Widget total;
  final Widget grid;
  final String legend;

  /// The button for the month's details.
  final Widget more;

  /// The day tapped, pinned at the bottom.
  final DayCard day;
}

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  CalendarView _view = CalendarView.stall;
  late DateTime _month = () {
    final t = nightDateFor(ref.read(clockProvider)());
    return DateTime.utc(t.year, t.month);
  }();

  /// The day tapped. Null until then: the newest day with something on it.
  DateTime? _picked;

  void _shift(int by) => setState(() {
    _month = DateTime.utc(_month.year, _month.month + by);
    _picked = null;
  });

  @override
  Widget build(BuildContext context) {
    void pick(DateTime d) => setState(() => _picked = d);
    final view = _view == CalendarView.stall
        ? stallMonthView(context, ref, _month, _picked, pick)
        : moneyMonthView(context, ref, _month, _picked, pick);
    return Scaffold(
      appBar: AppBar(title: Text(S.calendarTitle)),
      body: view.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const LoadError(),
        data: (v) => BottomActionPage(
          fromBottom: true,
          side: 12, // so each day is wide enough for a thumb
          action: v.day,
          groups: [
            [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ChoiceWrap<CalendarView>(
                      options: [
                        (CalendarView.stall, S.calendarStall),
                        (CalendarView.money, S.calendarMoney),
                      ],
                      selected: _view,
                      onSelected: (v) => setState(() {
                        _view = v;
                        _picked = null;
                      }),
                    ),
                    const SizedBox(height: 12),
                    v.total,
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ],
            [
              _MonthRow(month: _month, onShift: _shift),
              v.grid,
              const SizedBox(height: 4),
              Center(child: Working(v.legend)),
              Center(child: v.more),
            ],
          ],
        ),
      ),
    );
  }
}

class _MonthRow extends StatelessWidget {
  const _MonthRow({required this.month, required this.onShift});
  final DateTime month;
  final ValueChanged<int> onShift;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconButton(
        tooltip: S.prevMonth,
        icon: const Icon(Icons.chevron_left),
        onPressed: () => onShift(-1),
      ),
      Expanded(
        child: Text(
          monthLabel(month.year, month.month),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      IconButton(
        tooltip: S.nextMonth,
        icon: const Icon(Icons.chevron_right),
        onPressed: () => onShift(1),
      ),
    ],
  );
}
