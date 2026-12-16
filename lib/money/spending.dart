import 'categories.dart';
import 'dates.dart';
import 'sen.dart';

class Tx {
  const Tx({
    required this.date,
    required this.description,
    required this.sen,
    required this.dir,
    required this.category,
    this.leftOut = false,
    this.stall = false,
  });
  final DateTime date;
  final String description;

  /// Always positive; [dir] says in or out.
  final int sen;
  final Direction dir;
  final Category category;

  /// The seller chose to leave it out of totals.
  final bool leftOut;

  /// A stall business payment (decision B): it belongs to the stall's
  /// untung, so it is not your personal money in or out.
  final bool stall;

  /// Top-ups just move your own money, so they never count.
  bool get counts => category != Category.topUp && !leftOut && !stall;
  bool get isIn => dir == Direction.moneyIn;
}

class Totals {
  const Totals(this.moneyIn, this.moneyOut);
  final int moneyIn;
  final int moneyOut;
  int get net => moneyIn - moneyOut;

  String get working =>
      'Net ${rm(net)} = in ${rm(moneyIn)} − out ${rm(moneyOut)}';
}

Totals totals(Iterable<Tx> txs) {
  var i = 0, o = 0;
  for (final t in txs.where((t) => t.counts)) {
    if (t.isIn) {
      i += t.sen;
    } else {
      o += t.sen;
    }
  }
  return Totals(i, o);
}

Iterable<Tx> inMonth(Iterable<Tx> txs, int y, int m) =>
    txs.where((t) => t.date.year == y && t.date.month == m);

int fixedOut(Iterable<Tx> txs) => txs
    .where((t) => !t.isIn && t.counts && t.category.fixed)
    .fold(0, (a, t) => a + t.sen);

// ---------------------------------------------------------------------------
// Daily limit

const defaultSalaryThreshold = 50000; // RM500.00
const startingLimit = 5000; // RM50.00

class DailyLimit {
  const DailyLimit(this.sen, this.working);
  final int sen;
  final String working;
}

/// Your own limit if set. Otherwise 70% × (average income − average fixed
/// bills) ÷ 30, over months where income reached [salaryThreshold].
DailyLimit dailyLimit(
  Iterable<Tx> txs, {
  int? ownLimit,
  int salaryThreshold = defaultSalaryThreshold,
}) {
  if (ownLimit != null && ownLimit > 0) {
    return DailyLimit(ownLimit, 'your own daily limit');
  }
  final months = <(int, int)>{for (final t in txs) (t.date.year, t.date.month)};
  final incomeMonths = [
    for (final (y, m) in months)
      if (totals(inMonth(txs, y, m)).moneyIn >= salaryThreshold) (y, m),
  ];
  if (incomeMonths.isNotEmpty) {
    final n = incomeMonths.length;
    final income = roundDiv(
      incomeMonths.fold(
        0,
        (a, ym) => a + totals(inMonth(txs, ym.$1, ym.$2)).moneyIn,
      ),
      n,
    );
    final fixed = roundDiv(
      incomeMonths.fold(0, (a, ym) => a + fixedOut(inMonth(txs, ym.$1, ym.$2))),
      n,
    );
    if (income > fixed) {
      return DailyLimit(
        roundDiv((income - fixed) * 7, 300),
        '70% × (average income ${rm(income)} − fixed bills ${rm(fixed)}) ÷ 30 days',
      );
    }
  }
  return DailyLimit(
    startingLimit,
    'a starting limit of ${rm(startingLimit)} (add your income to tune it)',
  );
}

// ---------------------------------------------------------------------------
// Money calendar

class DayMoney {
  int moneyIn = 0;
  int moneyOut = 0;
  int fixed = 0;
  bool salary = false;
  final List<Tx> txs = [];

  /// Spending that counts toward the limit: rent and bills left out.
  int get spent => moneyOut - fixed;
}

final _salaryWords = words(['salary', 'gaji', 'payroll', 'allowance', 'elaun']);

Map<DateTime, DayMoney> dayMoney(
  Iterable<Tx> monthTxs, {
  int salaryThreshold = defaultSalaryThreshold,
}) {
  final map = <DateTime, DayMoney>{};
  for (final t in monthTxs) {
    final d = map[dayOf(t.date)] ??= DayMoney();
    d.txs.add(t);
    if (!t.counts) continue;
    if (t.isIn) {
      d.moneyIn += t.sen;
      if (t.category == Category.income &&
          (t.sen >= salaryThreshold || _salaryWords.hasMatch(t.description))) {
        d.salary = true;
      }
    } else {
      d.moneyOut += t.sen;
      if (t.category.fixed) d.fixed += t.sen;
    }
  }
  return map;
}

enum DayColour { none, salary, normal, over }

/// Green salary day, orange spent up to the limit, red over it.
DayColour dayColour(DayMoney? d, int limit) {
  if (d == null) return DayColour.none;
  if (d.salary) return DayColour.salary;
  if (d.spent > limit) return DayColour.over;
  if (d.spent > 0) return DayColour.normal;
  return DayColour.none;
}

// ---------------------------------------------------------------------------
// Spending chip

class SpendingChange {
  const SpendingChange({
    required this.now,
    required this.before,
    required this.days,
    required this.beforeYear,
    required this.beforeMonth,
  });
  final int now;
  final int before;

  /// Days compared in each month (1 to [days]).
  final int days;
  final int beforeYear;
  final int beforeMonth;

  int? get percent =>
      before == 0 ? null : roundDiv((now - before) * 100, before);

  String? get working {
    final pc = percent;
    if (pc == null) return null;
    final how = '(${rm(now)} − ${rm(before)}) ÷ ${rm(before)}';
    final word = pc > 0
        ? 'up ${pc.abs()}%'
        : pc < 0
        ? 'down ${pc.abs()}%'
        : 'the same';
    return 'Spending $word on days 1 to $days of last month: $how';
  }
}

/// Compares spending in month [y]-[m] with the month before, over the same
/// days. Pass [throughDay] (today's day) for the current month. The HTML
/// compared part of this month with all of last month.
SpendingChange spendingChange(
  Iterable<Tx> txs,
  int y,
  int m, {
  int? throughDay,
}) {
  final prev = DateTime.utc(y, m - 1);
  final days = throughDay ?? daysInMonth(y, m);
  final prevDays = days < daysInMonth(prev.year, prev.month)
      ? days
      : daysInMonth(prev.year, prev.month);
  int spent(int yy, int mm, int upTo) =>
      totals(inMonth(txs, yy, mm).where((t) => t.date.day <= upTo)).moneyOut;
  return SpendingChange(
    now: spent(y, m, days),
    before: spent(prev.year, prev.month, prevDays),
    days: days,
    beforeYear: prev.year,
    beforeMonth: prev.month,
  );
}
