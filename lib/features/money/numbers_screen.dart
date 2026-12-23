import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../data/money_repo.dart';
import '../../money/dates.dart';
import '../../money/insights.dart';
import '../../money/sen.dart';
import '../common/fields.dart';
import 'money_book.dart';
import 'money_screen.dart';

/// Where one month's money went, then a few facts about it. Each has its
/// working. No advice.
class NumbersScreen extends ConsumerWidget {
  const NumbersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookAsync = ref.watch(moneyBookProvider);
    final problem = loadProblem(bookAsync);
    if (problem != null) return Scaffold(appBar: AppBar(), body: problem);
    final book = bookAsync.value;
    final month = ref.watch(moneyMonthProvider);
    final text = Theme.of(context).textTheme;
    final change = book?.spendingChangeOf(month).working;
    return Scaffold(
      appBar: AppBar(title: Text(S.whereItWent)),
      body: SafeArea(
        child: book == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  if (book.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(S.noMoneyData),
                      ),
                    )
                  else ...[
                    MonthSwitch(
                      month: month,
                      canGoForward: !sameMonth(month, book.today),
                    ),
                    _WhereItWent(cats: book.whereItWentOf(month)),
                    if (change != null) ...[
                      const SizedBox(height: 8),
                      Working(change),
                    ],
                    const SizedBox(height: 4),
                    Working(S.topUpsNote),
                    const SizedBox(height: 20),
                    Text(S.theNumbers, style: text.headlineSmall),
                    const SizedBox(height: 4),
                    for (final i in book.numbersOf(month))
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(i.title, style: text.titleMedium),
                              const SizedBox(height: 4),
                              Text(i.text, style: text.bodyLarge),
                            ],
                          ),
                        ),
                      ),
                  ],
                ],
              ),
      ),
    );
  }
}

/// Every category, biggest first, with a bar.
class _WhereItWent extends StatelessWidget {
  const _WhereItWent({required this.cats});
  final List<CategorySpend> cats;

  @override
  Widget build(BuildContext context) {
    final total = cats.fold(0, (a, c) => a + c.sen);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (cats.isEmpty)
              Text(S.noSpendingMonth)
            else ...[
              for (final c in cats) ...[
                LabelValue(
                  c.category.label,
                  '${rm(c.sen)} · ${percent(c.sen, total)}%',
                  longValue: true,
                ),
                LinearProgressIndicator(
                  value: c.sen / cats.first.sen,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                  color: AppColors.gold,
                  // The theme's own track is gold too: every bar looked full.
                  backgroundColor: Theme.of(context).colorScheme.outline,
                ),
                const SizedBox(height: 8),
              ],
              Working(S.percentWorking(rm(total))),
            ],
          ],
        ),
      ),
    );
  }
}
