import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/strings.dart';
import '../common/fields.dart';
import '../../data/stall_repo.dart';
import '../../money/dates.dart';
import 'money_calendar.dart';
import 'stall_calendar.dart';

enum CalendarView { stall, money }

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

  void _shift(int by) =>
      setState(() => _month = DateTime.utc(_month.year, _month.month + by));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(S.calendarTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            ChoiceWrap<CalendarView>(
              options: const [
                (CalendarView.stall, S.calendarStall),
                (CalendarView.money, S.calendarMoney),
              ],
              selected: _view,
              onSelected: (v) => setState(() => _view = v),
            ),
            const SizedBox(height: 16),
            if (_view == CalendarView.stall)
              StallCalendar(month: _month, onShift: _shift)
            else
              MoneyCalendar(month: _month, onShift: _shift),
          ],
        ),
      ),
    );
  }
}
