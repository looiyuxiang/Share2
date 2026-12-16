import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../data/money_repo.dart';
import '../../data/stall_repo.dart';
import '../../money/sen.dart';
import '../common/fields.dart';
import '../split/split_home_screen.dart';
import 'money_book.dart';
import 'sample_money.dart';
import 'tx_widgets.dart';

/// Loads the sample statements and says so.
Future<void> loadSampleMoney(BuildContext context, WidgetRef ref) async {
  final now = ref.read(clockProvider)();
  await ref.read(moneyRepoProvider).loadSample(sampleMoney(now), now);
  ref.read(moneyMonthProvider.notifier).set(now);
  if (context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text(S.sampleMoneyLoaded)));
  }
}

class MoneyScreen extends ConsumerWidget {
  const MoneyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookAsync = ref.watch(moneyBookProvider);
    final problem = loadProblem(bookAsync);
    if (problem != null) return Scaffold(appBar: AppBar(), body: problem);
    final book = bookAsync.value;
    return Scaffold(
      appBar: AppBar(title: const Text(S.tabMoney)),
      body: SafeArea(
        child: book == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  if (book.isEmpty)
                    const _EmptyMoney()
                  else ...[
                    if (book.hasSample) const _SampleBanner(),
                    _MonthCard(book: book),
                    const SizedBox(height: 12),
                    _WhereItWent(book: book),
                    _Recent(book: book),
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.insights_outlined),
                        title: const Text(S.theNumbers),
                        subtitle: const Text(S.theNumbersHint),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/money/numbers'),
                      ),
                    ),
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.description_outlined),
                        title: const Text(S.uploadTitle),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/money/upload'),
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  const OweCard(),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.call_split),
                      title: const Text(S.splitTitle),
                      subtitle: const Text(S.yourBills),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/split'),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _EmptyMoney extends ConsumerWidget {
  const _EmptyMoney();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(S.moneyEmptyTitle, style: text.headlineSmall),
            const SizedBox(height: 8),
            Text(S.moneyEmptyHint, style: text.bodyLarge),
            const SizedBox(height: 16),
            MainButton(
              label: S.addByHand,
              icon: Icons.edit_outlined,
              onPressed: () => showAddTxSheet(context),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: () => context.push('/money/upload'),
              icon: const Icon(Icons.description_outlined),
              label: const Text(S.uploadTitle),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: () => loadSampleMoney(context, ref),
              child: const Text(S.trySampleMoney),
            ),
          ],
        ),
      ),
    );
  }
}

class _SampleBanner extends ConsumerWidget {
  const _SampleBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) => Card(
    color: AppColors.gold.withValues(alpha: 0.2),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(S.sampleMoneyBanner),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => ref.read(moneyRepoProvider).clearSample(),
              child: const Text(S.clearSampleMoney),
            ),
          ),
        ],
      ),
    ),
  );
}

/// The main thing: this month's net flow, money in and money out.
class _MonthCard extends ConsumerWidget {
  const _MonthCard({required this.book});
  final MoneyBook book;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(moneyMonthProvider);
    final text = Theme.of(context).textTheme;
    final t = book.totalsOf(month);
    final change = book.spendingChangeOf(month).working;
    final atToday =
        month.year == book.today.year && month.month == book.today.month;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MonthSwitch(month: month, canGoForward: !atToday),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(S.netFlow, style: text.titleMedium),
                  Text(
                    rm(t.net, sign: true),
                    style: text.displaySmall?.copyWith(
                      color: profitColour(context, t.net),
                    ),
                  ),
                  Working(
                    S.netWorking(
                      rm(t.net),
                      rm(t.moneyIn),
                      rm(t.moneyOut),
                    ),
                  ),
                  const SizedBox(height: 12),
                  LabelValue(S.moneyIn, rm(t.moneyIn)),
                  LabelValue(S.moneyOut, rm(t.moneyOut)),
                  if (change != null) ...[
                    const SizedBox(height: 8),
                    Working(change),
                  ],
                  const SizedBox(height: 4),
                  const Working(S.topUpsNote),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ‹ December 2026 ›, shared by Money, the Money calendar and The numbers.
class MonthSwitch extends ConsumerWidget {
  const MonthSwitch({super.key, required this.month, this.canGoForward = true});
  final DateTime month;
  final bool canGoForward;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shift = ref.read(moneyMonthProvider.notifier).shift;
    return Row(
      children: [
        IconButton(
          tooltip: S.prevMonth,
          icon: const Icon(Icons.chevron_left),
          onPressed: () => shift(-1),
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
          onPressed: canGoForward ? () => shift(1) : null,
        ),
      ],
    );
  }
}

class _WhereItWent extends ConsumerWidget {
  const _WhereItWent({required this.book});
  final MoneyBook book;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(moneyMonthProvider);
    final cats = book.whereItWentOf(month);
    final total = cats.fold(0, (a, c) => a + c.sen);
    final top = cats.take(5).toList();
    return Card(
      child: ExpansionTile(
        leading: const Icon(Icons.pie_chart_outline),
        title: const Text(S.whereItWent),
        subtitle: top.isEmpty
            ? const Text(S.noSpendingMonth)
            : Text('${top.first.category.label} ${rm(top.first.sen)}'),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          for (final c in top) ...[
            LabelValue(
              c.category.label,
              '${rm(c.sen)} · ${percentOfText(c.sen, total)}',
            ),
            LinearProgressIndicator(
              value: c.sen / top.first.sen,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
              color: AppColors.gold,
            ),
            const SizedBox(height: 8),
          ],
          if (top.isNotEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: Working(S.percentWorking(rm(total))),
            ),
        ],
      ),
    );
  }
}

String percentOfText(int part, int whole) =>
    whole == 0 ? '0%' : '${roundDiv(part * 100, whole)}%';

class _Recent extends ConsumerWidget {
  const _Recent({required this.book});
  final MoneyBook book;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(moneyMonthProvider);
    final list = book.inMonthOf(month).reversed.take(4).toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    S.recent,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                TextButton(
                  onPressed: () => context.push('/money/all'),
                  child: const Text(S.seeAll),
                ),
              ],
            ),
            if (list.isEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text(S.nothingYet),
              ),
            for (final s in list)
              TxTile(saved: s, onTap: () => showTxSheet(context, s)),
          ],
        ),
      ),
    );
  }
}
