import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../data/stall_repo.dart';
import '../../money/dates.dart';
import '../../money/sen.dart';
import '../../money/tng_fee.dart';
import '../common/fields.dart';
import 'stall_book.dart';

/// Money through the TNG merchant QR this month, how near it is to
/// RM4,000.00, and the fee with its working.
class TngScreen extends ConsumerStatefulWidget {
  const TngScreen({super.key});

  @override
  ConsumerState<TngScreen> createState() => _TngScreenState();
}

class _TngScreenState extends ConsumerState<TngScreen> {
  int _shift = 0;

  @override
  Widget build(BuildContext context) {
    final bookAsync = ref.watch(stallBookProvider);
    final problem = loadProblem(bookAsync);
    if (problem != null) return Scaffold(appBar: AppBar(), body: problem);
    final book = bookAsync.value;
    final today = nightDateFor(ref.watch(clockProvider)());
    final month = DateTime(today.year, today.month + _shift);
    return Scaffold(
      appBar: AppBar(title: Text(S.tngTitle)),
      body: SafeArea(
        child: book == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  MonthRow(
                    month: month,
                    onShift: (by) => setState(() => _shift += by),
                    canGoForward: _shift < 0,
                  ),
                  const SizedBox(height: 12),
                  ..._month(context, book.tngMonth(month.year, month.month)),
                  const SizedBox(height: 16),
                  Working(S.tngNotes),
                ],
              ),
      ),
    );
  }

  List<Widget> _month(BuildContext context, TngMonth m) {
    final text = Theme.of(context).textTheme;
    final limit = rm(tngFreeLimitSen);
    Widget line(String label, int sen, {TextStyle? style}) => SizedBox(
      width: double.infinity,
      child: LabelValue(label, rm(sen), style: style),
    );
    final how = '${rm(m.collected)} × 0.5% = ${rm(m.fee)}';
    return [
      BigAmount(label: S.tngCollected, amount: rm(m.collected)),
      Text(S.tngOfLimit(limit), style: text.titleMedium),
      const SizedBox(height: 8),
      ClipRRect(
        borderRadius: BorderRadius.circular(99),
        child: LinearProgressIndicator(
          value: m.overLimit ? 1 : m.collected / tngFreeLimitSen,
          minHeight: 10,
          color: AppColors.gold,
          backgroundColor: Theme.of(context).colorScheme.outline,
        ),
      ),
      const SizedBox(height: 12),
      Text(
        !m.hasFee
            ? S.tngNoFeeYet
            : m.overLimit
            ? S.tngOver(limit)
            : S.tngLeft(rm(m.left), limit),
        style: text.bodyLarge,
      ),
      if (m.fee > 0) ...[
        const SizedBox(height: 12),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                line(S.tngFee, m.fee),
                Working(how),
                if (m.refund > 0)
                  line(S.tngRefund(dayLabel(m.refundBy)), -m.refund),
                const Divider(height: 20),
                line(S.tngCost, m.cost, style: text.titleMedium),
              ],
            ),
          ),
        ),
      ],
      if (m.notMarked.isNotEmpty) ...[
        const SizedBox(height: 12),
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: ExpansionTile(
            title: Text(
              S.tngNotMarked(
                m.notMarked.length,
                rm(m.notMarked.values.fold(0, (a, b) => a + b)),
              ),
            ),
            childrenPadding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              for (final MapEntry(key: night, value: sen)
                  in m.notMarked.entries)
                AmountTile(
                  title: dayLabel(night),
                  amount: rm(sen),
                  onTap: () => context.push('/stall/night/${nightKey(night)}'),
                ),
            ],
          ),
        ),
      ],
    ];
  }
}
