import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/strings.dart';
import '../common/fields.dart';
import '../../data/money_repo.dart';
import 'money_book.dart';
import 'money_screen.dart';

/// Facts about one month, each with its working. No advice.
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
    return Scaffold(
      appBar: AppBar(title: const Text(S.theNumbers)),
      body: SafeArea(
        child: book == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  if (book.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text(S.noMoneyData),
                      ),
                    )
                  else ...[
                    MonthSwitch(
                      month: month,
                      canGoForward:
                          !(month.year == book.today.year &&
                              month.month == book.today.month),
                    ),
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
