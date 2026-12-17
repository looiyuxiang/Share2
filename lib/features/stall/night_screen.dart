import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/strings.dart';
import '../../data/stall_repo.dart';
import '../../money/dates.dart';
import '../../money/jadual.dart';
import '../../money/sen.dart';
import '../../money/stall.dart';
import '../common/fields.dart';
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

    Widget line(String label, int sen, {bool bold = false}) => SizedBox(
      width: double.infinity,
      child: LabelValue(label, rm(sen), style: bold ? text.titleMedium : null),
    );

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
                    line(S.cashSalesLabel, n.cashSales),
                    line(S.qrSalesLabel, n.qrIn),
                    line(S.salesLabel, n.sales, bold: true),
                    const SizedBox(height: 8),
                    line(S.stallFees, n.fees),
                    line(S.suppliesCash, n.cashForSupplies),
                    line(S.qrOut, n.qrOut),
                    for (final c in n.stock)
                      line('${S.stockUsed}: ${c.working}', c.sen),
                    line(S.costsLabel, n.costs, bold: true),
                    const SizedBox(height: 4),
                    Working(n.costsWorking),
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
                title: Text(
                  [
                    book.placeName(row.placeId?.toString()),
                    row.runBy,
                  ].where((s) => s.isNotEmpty).join(' · ').ifEmpty(S.tabStall),
                ),
                subtitle: Text(
                  !resting && i < n.stalls.length
                      ? '${n.stalls[i].working}\n${StallBook.entryOf(row).cashWorking}'
                      : StallBook.entryOf(row).cashWorking,
                ),
                isThreeLine: true,
                trailing: const Icon(Icons.edit_outlined),
                onTap: () => showPackUpSheet(context, row),
              ),
            ),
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
                                ? q.guessReason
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
                title: const Text(S.addMissedNight),
                subtitle: const Text(S.addMissedNightHelp),
                onTap: () => showStartSheet(context, night: date),
              ),
            ),
          ],
          const SizedBox(height: 8),
          SwitchListTile(
            title: const Text(S.notSelling),
            subtitle: const Text(S.notSellingHelp),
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

extension on String {
  String ifEmpty(String other) => isEmpty ? other : this;
}
