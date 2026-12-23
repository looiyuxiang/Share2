import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/saved_text.dart';
import '../../app/strings.dart';
import '../../data/stall_repo.dart';
import '../../money/dates.dart';
import '../../money/jadual.dart';
import '../../money/sen.dart';
import '../../money/stall.dart';
import '../common/fields.dart';
import 'night_lines.dart';
import 'stall_book.dart';
import 'qr_screen.dart';
import 'stall_sheets.dart';

/// One night's full working: result, each stall, costs, QR, stock.
class NightScreen extends ConsumerWidget {
  const NightScreen({super.key, required this.nightKeyText});
  final String nightKeyText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = parseNightKey(nightKeyText);
    final bookAsync = ref.watch(stallBookProvider);
    final problem = loadProblem(bookAsync);
    if (problem != null) return Scaffold(appBar: AppBar(), body: problem);
    final book = bookAsync.value;
    return Scaffold(
      appBar: AppBar(title: Text(dayLabel(date, year: true))),
      body: book == null
          ? const Center(child: CircularProgressIndicator())
          : _Body(book: book, date: date),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.book, required this.date});
  final StallBook book;
  final DateTime date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = book.night(date) ?? calcNight(date: date);
    final rows = book.rows[date] ?? const [];
    final resting = book.isResting(date);
    final text = Theme.of(context).textTheme;
    final qr = book.qrOn(date);
    final qrWorking = book.qrIn(date).working;
    final per = n.perItem;

    // With one stall the numbers are already in the night's card.
    String eachLine(StallResult s) {
      final p = s.perItem;
      return p == null || n.stalls.length < 2
          ? ''
          : '\n${S.eachItem(s.entry.sold, rm(p.price), rm(p.cost), rm(p.profit))}';
    }

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!n.counts && rows.isEmpty)
                    Text(S.nothingThisNight, style: text.bodyLarge)
                  else ...[
                    Text(
                      profitText(n.profit),
                      style: text.headlineMedium?.copyWith(
                        color: profitColour(context, n.profit),
                        fontFamily: 'PlusJakartaSans',
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Working(n.working),
                    const Divider(height: 28),
                    NightLines(night: n),
                    const SizedBox(height: 4),
                    Working(n.costsWorking),
                    if (per != null) ...[
                      const Divider(height: 28),
                      SizedBox(
                        width: double.infinity,
                        child: LabelValue(S.soldItems, '${n.sold}'),
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: LabelValue(S.avgPrice, rm(per.price)),
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: LabelValue(S.costEach, rm(per.cost)),
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: LabelValue(
                          S.profitEach,
                          rm(per.profit),
                          style: text.titleMedium,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Working(n.perItemWorking),
                    ],
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (n.splitBy != SplitBy.none)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Working(
                n.splitBy == SplitBy.sold ? S.splitBySold : S.splitByCash,
              ),
            ),
          // Each stall, with its own working; tap to fix.
          for (final (i, row) in rows.indexed)
            Card(
              child: ListTile(
                title: Text(book.stallName(row)),
                subtitle: Text(
                  !resting && i < n.stalls.length
                      ? '${n.stalls[i].working}${eachLine(n.stalls[i])}\n${StallBook.entryOf(row).cashWorking}'
                      : StallBook.entryOf(row).cashWorking,
                ),
                isThreeLine: true,
                trailing: const Icon(Icons.edit_outlined),
                onTap: () => row.floatEndSen == null
                    ? context.push('/packup/${row.id}')
                    : showStallSheet(context, row),
              ),
            ),
          // Bought stock counted here, so a wrong one can be taken out again.
          for (final c in n.stock)
            Card(
              child: ListTile(
                leading: const Icon(Icons.inventory_2_outlined),
                title: Text(c.label),
                subtitle: Text(c.nights == 1 ? rm(c.sen) : c.working),
                trailing: IconButton(
                  tooltip: S.delete,
                  icon: const Icon(Icons.close),
                  onPressed: () async {
                    final repo = ref.read(stallRepoProvider);
                    if (await askDelete(context, S.removeCostAsk(c.label))) {
                      await repo.deleteStock(int.parse(c.buyId));
                    }
                  },
                ),
              ),
            ),
          if (qrWorking != null) ...[
            const SizedBox(height: 8),
            Working(qrWorking),
          ],
          if (qr.isNotEmpty)
            Card(
              child: ExpansionTile(
                title: Text('${S.qrPayments} (${qr.length})'),
                children: [
                  for (final q in qr)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: AmountTile(
                        title: qrLabel(q),
                        subtitle:
                            '${q.hasTime ? timeLabel(q.at) : S.fromStatement} · '
                            '${isBusiness(q)
                                ? S.business
                                : needsCheck(q)
                                ? savedText(q.guessReason)
                                : S.personal}',
                        amount: qrAmount(q),
                        onTap: () => showQrSheet(context, q),
                      ),
                    ),
                ],
              ),
            ),
          // A night you forgot to start: add it here, up to tonight.
          if (!resting &&
              !date.isAfter(nightDateFor(ref.watch(clockProvider)()))) ...[
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.add_circle_outline),
                title: Text(S.addMissedNight),
                subtitle: Text(S.addMissedNightHelp),
                onTap: () =>
                    context.push('/stall/start?night=${nightKey(date)}'),
              ),
            ),
          ],
          const SizedBox(height: 8),
          SwitchListTile(
            title: Text(S.notSelling),
            subtitle: Text(S.notSellingHelp),
            value: resting,
            onChanged: (v) => ref.read(stallRepoProvider).setResting(date, v),
          ),
          if (resting)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(S.whyRest, style: text.labelLarge),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (r, label) in [
                        (RestReason.hujan, S.hujan),
                        (RestReason.takBuka, S.takBuka),
                      ])
                        ChoiceChip(
                          label: Text(label),
                          selected: book.snap.restReason(date) == r,
                          onSelected: (on) => ref
                              .read(stallRepoProvider)
                              .setResting(
                                date,
                                true,
                                reason: on ? r : RestReason.none,
                              ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
