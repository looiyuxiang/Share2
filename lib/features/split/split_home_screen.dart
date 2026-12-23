import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/strings.dart';
import '../../app/usage.dart';
import '../../data/bill_repo.dart';
import '../../money/sen.dart';
import '../common/bottom_action.dart';
import '../common/fields.dart';
import 'bill_draft.dart';
import 'bill_messages.dart';

/// Friends owe you, and you owe, from saved bills.
class OweCard extends ConsumerWidget {
  const OweCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = ref.watch(owedProvider);
    if (o == null || (o.owedToYou == 0 && o.youOwe == 0)) {
      return const SizedBox.shrink();
    }
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (o.owedToYou > 0) ...[
              LabelValue(
                S.friendsOweYou,
                rm(o.owedToYou),
                style: text.titleMedium,
              ),
              Working(S.acrossPeople(o.peopleOweYou)),
            ],
            if (o.owedToYou > 0 && o.youOwe > 0) const Divider(height: 20),
            if (o.youOwe > 0) ...[
              LabelValue(S.youOwe, rm(o.youOwe), style: text.titleMedium),
              Working(S.acrossBills(o.billsYouOwe)),
            ],
          ],
        ),
      ),
    );
  }
}

enum _Filter { all, owed, paid }

class SplitHomeScreen extends ConsumerStatefulWidget {
  const SplitHomeScreen({super.key});

  @override
  ConsumerState<SplitHomeScreen> createState() => _SplitHomeScreenState();
}

class _SplitHomeScreenState extends ConsumerState<SplitHomeScreen> {
  _Filter _filter = _Filter.all;
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final billsAsync = ref.watch(billsProvider);
    final problem = loadProblem(billsAsync);
    if (problem != null) return Scaffold(appBar: AppBar(), body: problem);
    final bills = billsAsync.value ?? const <SavedBillView>[];
    final text = Theme.of(context).textTheme;
    final q = _q.trim().toLowerCase();
    final shown = bills.where((b) {
      if (bills.length <= 5) return true; // no search and filter shown
      if (_filter == _Filter.owed && b.settled) return false;
      if (_filter == _Filter.paid && !b.settled) return false;
      if (q.isEmpty) return true;
      return '${b.bill.title} ${b.people.map((p) => p.shownName).join(' ')}'
          .toLowerCase()
          .contains(q);
    }).toList();

    String? lastMonth;
    final rows = <Widget>[];
    for (final b in shown) {
      final m = monthLabel(b.date.year, b.date.month);
      if (m != lastMonth) {
        rows.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
            child: Text(m, style: text.labelLarge),
          ),
        );
        lastMonth = m;
      }
      final n = b.others.length;
      rows.add(
        Card(
          child: ListTile(
            title: LabelValue(b.bill.title, rm(b.total)),
            subtitle: Text(
              '${S.billLine(dayLabel(b.date), whoPaidText(b), b.people.length)}\n'
              '${b.settled ? S.allPaidPill : S.paidPill(b.paidBack, n)}',
            ),
            isThreeLine: true,
            onTap: () => context.push('/split/bill/${b.bill.id}'),
          ),
        ),
      );
    }

    // A bill started and not saved yet.
    final draft = ref.watch(billDraftProvider);
    final started = draft.items.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(S.splitTitle)),
      bottomNavigationBar: PinnedBar(
        children: [
          TextButton.icon(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () {
              // Counted here: from a new bill it is counted already.
              ref.read(usageProvider).count(UsageEvent.billStarted);
              context.push('/split/quick');
            },
            icon: const Icon(Icons.local_drink_outlined),
            label: Text(S.quickSplit),
          ),
          const SizedBox(height: 4),
          MainButton(
            label: started
                ? S.continueBill(
                    draft.title.trim().isEmpty
                        ? draft.items.first.name
                        : draft.title.trim(),
                  )
                : S.splitNew,
            icon: Icons.call_split,
            onPressed: () => context.push('/split/new'),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          children: [
            const OweCard(),
            const SizedBox(height: 8),
            Text(S.yourBills, style: text.headlineSmall),
            const SizedBox(height: 8),
            if (bills.isEmpty) ...[
              Text(S.noBills),
              if (!started)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: () {
                      ref.read(billDraftProvider.notifier).update(withSample);
                      context.push('/split/new');
                    },
                    child: Text(S.trySampleReceipt),
                  ),
                ),
            ] else ...[
              // A few bills need no search.
              if (bills.length > 5) ...[
                TextField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: S.searchBills,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (v) => setState(() => _q = v),
                ),
                const SizedBox(height: 8),
                ChoiceWrap<_Filter>(
                  options: [
                    (_Filter.all, S.filterAll),
                    (_Filter.owed, S.filterOwed),
                    (_Filter.paid, S.filterPaid),
                  ],
                  selected: _filter,
                  onSelected: (f) => setState(() => _filter = f),
                ),
              ],
              if (shown.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(S.noBillsMatch),
                ),
              ...rows,
            ],
          ],
        ),
      ),
    );
  }
}
