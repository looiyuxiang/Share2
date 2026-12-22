import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/lock_repo.dart';
import '../../data/money_repo.dart';
import '../../data/stall_repo.dart';
import '../../money/dates.dart';
import '../../money/insights.dart';
import '../../money/spending.dart';

/// Everything the Money screens need, worked out once from saved rows.
class MoneyBook {
  MoneyBook({required this.saved, required this.settings, required this.today})
    : txs = [for (final s in saved) s.tx] {
    limit = dailyLimit(
      txs,
      ownLimit: settings.ownLimitSen,
      salaryThreshold: settings.salaryThresholdSen,
    );
  }

  final List<SavedTx> saved;
  final List<Tx> txs;
  final MoneySettings settings;
  final DateTime today;
  late final DailyLimit limit;

  bool get isEmpty => saved.isEmpty;
  bool get hasSample => saved.any((s) => s.source == TxSource.sample);

  List<SavedTx> inMonthOf(DateTime month) => [
    for (final s in saved)
      if (sameMonth(s.tx.date, month)) s,
  ];

  /// Days to count in [month]: up to today in the current month.
  int daysCounted(DateTime month) => sameMonth(month, today)
      ? today.day
      : daysInMonth(month.year, month.month);

  Totals totalsOf(DateTime month) =>
      totals(inMonth(txs, month.year, month.month));

  SpendingChange spendingChangeOf(DateTime month) => spendingChange(
    txs,
    month.year,
    month.month,
    throughDay: sameMonth(month, today) ? today.day : null,
  );

  List<CategorySpend> whereItWentOf(DateTime month) =>
      whereItWent(inMonth(txs, month.year, month.month));

  Map<DateTime, DayMoney> daysOf(DateTime month) => dayMoney(
    inMonth(txs, month.year, month.month),
    salaryThreshold: settings.salaryThresholdSen,
  );

  List<Insight> numbersOf(DateTime month) => theNumbers(
    txs,
    y: month.year,
    m: month.month,
    days: daysCounted(month),
    limit: limit,
    salaryThreshold: settings.salaryThresholdSen,
  );
}

final moneyBookProvider = Provider<AsyncValue<MoneyBook>>((ref) {
  ref.watch(languageProvider); // the limit keeps its working in words
  final txs = ref.watch(txsProvider);
  final settings = ref.watch(moneySettingsProvider);
  final now = ref.watch(clockProvider)();
  if (txs.hasError) return AsyncValue.error(txs.error!, txs.stackTrace!);
  final list = txs.value;
  if (list == null) return const AsyncValue.loading();
  return AsyncValue.data(
    MoneyBook(
      saved: list,
      settings: settings.value ?? const MoneySettings(),
      today: dayOf(now),
    ),
  );
});
