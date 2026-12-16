/// "The numbers": facts about one month of spending, each with its working.
/// Ported from the HTML's stats and localInsights, without the advice lines
/// ("Aim for at least 20%", "Cooking 2 more meals could save…").
library;

import 'categories.dart';
import 'dates.dart';
import 'sen.dart';
import 'spending.dart';

class CategorySpend {
  const CategorySpend(this.category, this.sen);
  final Category category;
  final int sen;
}

/// Money out by category this month, biggest first. Top-ups and rows left
/// out don't count.
List<CategorySpend> whereItWent(Iterable<Tx> monthTxs) {
  final by = <Category, int>{};
  for (final t in monthTxs.where((t) => t.counts && !t.isIn)) {
    by[t.category] = (by[t.category] ?? 0) + t.sen;
  }
  final list = [for (final e in by.entries) CategorySpend(e.key, e.value)];
  // Ties keep category order, so the list never jumps around.
  list.sort((a, b) {
    final c = b.sen.compareTo(a.sen);
    return c != 0 ? c : a.category.index.compareTo(b.category.index);
  });
  return list;
}

/// Whole percent of [part] in [whole], rounded like the HTML.
int percent(int part, int whole) => whole == 0 ? 0 : roundDiv(part * 100, whole);

class Insight {
  const Insight(this.title, this.text);
  final String title;
  final String text;
}

final _regularWords = words([
  'netflix',
  'spotify',
  'unifi',
  'maxis',
  'celcom',
  'digi',
  'youtube',
  'apple',
  'icloud',
  'disney',
  'astro',
  'gym',
  'ptptn',
  'rent',
]);

/// A merchant name for grouping: no brackets, no long numbers, capitals,
/// at most 24 letters.
String merchantKey(String description) {
  final k = description
      .replaceAll(RegExp(r'\(.*?\)|\d{3,}'), '')
      .trim()
      .toUpperCase();
  return k.length > 24 ? k.substring(0, 24) : k;
}

String _prefix(String s) => s.length > 10 ? s.substring(0, 10) : s;

/// The numbers for month [y]-[m]. [days] is how many days to count: today's
/// day for the current month, else the whole month.
List<Insight> theNumbers(
  List<Tx> all, {
  required int y,
  required int m,
  required int days,
  required DailyLimit limit,
  int salaryThreshold = defaultSalaryThreshold,
}) {
  final month = inMonth(all, y, m).toList();
  final list = month.where((t) => t.counts).toList();
  final t = totals(list);
  final out = <Insight>[];

  if (t.moneyIn > 0) {
    final rate = percent(t.net, t.moneyIn);
    out.add(
      Insight(
        'Savings rate',
        t.net >= 0
            ? 'You kept $rate% of your income: net ${rm(t.net)} ÷ income ${rm(t.moneyIn)}.'
            : 'You spent more than came in: net ${rm(t.net)} ÷ income ${rm(t.moneyIn)} = −${rate.abs()}%.',
      ),
    );
  }

  final spent = t.moneyOut;
  final cats = whereItWent(list);
  if (cats.isNotEmpty) {
    final top = cats.first;
    out.add(
      Insight(
        'Biggest category',
        '${top.category.label} took ${rm(top.sen)}, which is '
            '${percent(top.sen, spent)}% of ${rm(spent)} spent.',
      ),
    );
  }

  // Weekend against weekday, per day.
  var weekend = 0, weekday = 0, weekendDays = 0, weekdayDays = 0;
  for (var d = 1; d <= days; d++) {
    final wd = day(y, m, d).weekday;
    if (wd >= DateTime.saturday) {
      weekendDays++;
    } else {
      weekdayDays++;
    }
  }
  // Only the days counted: a row dated later this month (imported ahead of
  // time) would otherwise be divided by too few days.
  for (final x in list.where((x) => !x.isIn && x.date.day <= days)) {
    if (x.date.weekday >= DateTime.saturday) {
      weekend += x.sen;
    } else {
      weekday += x.sen;
    }
  }
  final weAvg = weekendDays == 0 ? 0 : roundDiv(weekend, weekendDays);
  final wkAvg = weekdayDays == 0 ? 0 : roundDiv(weekday, weekdayDays);
  if (weAvg > 0 && wkAvg > 0) {
    final times = roundDiv(weAvg * 10, wkAvg);
    out.add(
      Insight(
        'Weekend vs weekday',
        'On weekends you spend ${rm(weAvg)} a day (${rm(weekend)} ÷ $weekendDays days), '
            'against ${rm(wkAvg)} on weekdays (${rm(weekday)} ÷ $weekdayDays days): '
            '${times ~/ 10}.${times % 10}×.',
      ),
    );
  }

  int cat(Category c) => cats
      .where((x) => x.category == c)
      .fold(0, (a, x) => a + x.sen);
  final food = cat(Category.food);
  if (food > 0) {
    out.add(
      Insight(
        'Eating out',
        'Food and drinks cost ${rm(food)}, ${percent(food, spent)}% of ${rm(spent)} spent.',
      ),
    );
  }
  final fixed = cat(Category.rent) + cat(Category.bills);
  if (fixed > 0) {
    out.add(
      Insight(
        'Fixed commitments',
        'Rent and bills took ${rm(fixed)}, ${percent(fixed, spent)}% of spending. '
            'Day-to-day spending was ${rm(spent - fixed)} = ${rm(spent)} − ${rm(fixed)}.',
      ),
    );
  }

  final dm = dayMoney(month, salaryThreshold: salaryThreshold);
  final red = dm.values
      .where((d) => dayColour(d, limit.sen) == DayColour.over)
      .length;
  out.add(
    Insight(
      'Over-limit days',
      '$red red day${red == 1 ? '' : 's'} this month, each above your daily '
          'limit of ${rm(limit.sen)}.',
    ),
  );

  // Payments that came out in two or more months. Grouped by the start of
  // the merchant name, so "(POS) NETFLIX" still matches itself and
  // "NETFLIX.COM KL" is not listed again next to "NETFLIX.COM". Rows left
  // out of totals don't count.
  final counted = all.where((x) => x.counts && !x.isIn).toList();
  final monthsOf = <String, Set<(int, int)>>{};
  final nameOf = <String, String>{};
  for (final x in counted) {
    final p = _prefix(merchantKey(x.description));
    if (p.isEmpty) continue;
    (monthsOf[p] ??= {}).add((x.date.year, x.date.month));
    nameOf.putIfAbsent(p, () => x.description);
  }
  final regular = <String>[];
  final seen = <String>{};
  for (final x in list.where((x) => !x.isIn)) {
    final k = merchantKey(x.description);
    final p = _prefix(k);
    if (p.isEmpty || !_regularWords.hasMatch(k) || !seen.add(p)) continue;
    if ((monthsOf[p]?.length ?? 0) >= 2) regular.add(nameOf[p]!);
  }
  if (regular.isNotEmpty) {
    regular.sort();
    out.add(
      Insight(
        'Regular payments',
        'These came out in two or more months: ${regular.take(5).join(', ')}.',
      ),
    );
  }
  return out;
}
