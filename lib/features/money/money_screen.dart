import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/strings.dart';
import '../../data/money_repo.dart';
import '../../data/stall_repo.dart';
import '../../money/dates.dart';
import '../../money/sen.dart';
import '../common/bottom_action.dart';
import '../common/fields.dart';
import '../split/split_home_screen.dart';
import 'money_book.dart';
import 'money_more_sheet.dart';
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
    ).showSnackBar(SnackBar(content: Text(S.sampleMoneyLoaded)));
  }
}

/// The month's spending, and the button to add more. The rest is one tap
/// away.
class MoneyScreen extends ConsumerWidget {
  const MoneyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookAsync = ref.watch(moneyBookProvider);
    final problem = loadProblem(bookAsync);
    if (problem != null) return Scaffold(appBar: AppBar(), body: problem);
    final book = bookAsync.value;
    return Scaffold(
      appBar: AppBar(title: Text(S.tabMoney)),
      body: book == null
          ? const Center(child: CircularProgressIndicator())
          : BottomActionPage(
              action: MainButton(
                label: S.addSpending,
                icon: Icons.add,
                onPressed: () => context.push('/spend'),
              ),
              groups: [
                if (book.isEmpty)
                  const [_EmptyMoney()]
                else ...[
                  [
                    if (book.hasSample) const _SampleBanner(),
                    _MonthTotal(book: book),
                  ],
                  [_Recent(book: book)],
                ],
                [
                  const OweCard(),
                  const _SplitRow(),
                  if (!book.isEmpty)
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: () => showMoneyMore(context),
                      icon: const Icon(Icons.expand_less),
                      label: Text(S.moneyMore, textAlign: TextAlign.center),
                    ),
                ],
              ],
            ),
    );
  }
}

class _SplitRow extends StatelessWidget {
  const _SplitRow();

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.symmetric(vertical: 4),
    clipBehavior: Clip.antiAlias,
    child: ListTile(
      minTileHeight: 60,
      leading: const Icon(Icons.call_split),
      title: Text(S.splitTitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push('/split'),
    ),
  );
}

class _EmptyMoney extends ConsumerWidget {
  const _EmptyMoney();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(S.moneyEmptyTitle, style: text.headlineMedium),
        const SizedBox(height: 8),
        Text(S.moneyEmptyHint, style: text.bodyLarge),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          style: bigOutlined(context),
          onPressed: () => context.push('/money/upload'),
          icon: const Icon(Icons.description_outlined),
          label: Text(S.uploadTitle, textAlign: TextAlign.center),
        ),
        const SizedBox(height: 4),
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
          onPressed: () => loadSampleMoney(context, ref),
          child: Text(S.trySampleMoney, textAlign: TextAlign.center),
        ),
      ],
    );
  }
}

class _SampleBanner extends ConsumerWidget {
  const _SampleBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) => Card(
    margin: const EdgeInsets.only(bottom: 8),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline),
              const SizedBox(width: 12),
              Expanded(child: Text(S.sampleMoneyBanner)),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => ref.read(moneyRepoProvider).clearSample(),
              child: Text(S.clearSampleMoney),
            ),
          ),
        ],
      ),
    ),
  );
}

/// The main thing: what you spent this month.
class _MonthTotal extends ConsumerWidget {
  const _MonthTotal({required this.book});
  final MoneyBook book;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(moneyMonthProvider);
    final t = book.totalsOf(month);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MonthSwitch(month: month, canGoForward: !sameMonth(month, book.today)),
        BigAmount(label: S.spent, amount: rm(t.moneyOut), working: t.working),
        const SizedBox(height: 12),
      ],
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

class _Recent extends ConsumerWidget {
  const _Recent({required this.book});
  final MoneyBook book;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(moneyMonthProvider);
    final list = book.inMonthOf(month).reversed.take(3).toList();
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // At large text the button drops under the title.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(S.recent, style: Theme.of(context).textTheme.titleMedium),
                TextButton(
                  onPressed: () => context.push('/money/all'),
                  child: Text(S.seeAll),
                ),
              ],
            ),
            if (list.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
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
