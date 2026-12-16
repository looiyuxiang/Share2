import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../data/stall_repo.dart';
import '../../money/dates.dart';
import '../../money/sen.dart';
import '../../money/stall.dart';
import '../common/fields.dart';
import 'stall_book.dart';

/// Best spots, trend and stock in use. Facts and working only, no advice.
class ReportScreen extends ConsumerWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookAsync = ref.watch(stallBookProvider);
    final problem = loadProblem(bookAsync);
    if (problem != null) return Scaffold(appBar: AppBar(), body: problem);
    final book = bookAsync.value;
    final now = ref.watch(clockProvider)();
    return Scaffold(
      appBar: AppBar(title: const Text(S.reportTitle)),
      body: book == null
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: _Body(book: book, today: nightDateFor(now)),
            ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.book, required this.today});
  final StallBook book;
  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final ranks = rankSpots(book.nights.values);
    final maxAvg = ranks.fold(
      1,
      (a, r) => r.average.abs() > a ? r.average.abs() : a,
    );
    final trend = salesTrend(book.nights.values, today);
    final stock = book.stockInUse;

    Widget section(String title, String? sub, List<Widget> children) => Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 8,
            children: [
              Text(title, style: text.headlineSmall),
              if (sub != null) Text(sub, style: text.bodyMedium),
            ],
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ],
      ),
    );

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        section(S.bestSpots, S.bestSpotsSub, [
          if (ranks.isEmpty) const Text(S.bestSpotsEmpty),
          for (final r in ranks) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.placeId == null
                            ? S.noPlaceSet
                            : book.placeName(r.placeId),
                        style: text.titleMedium,
                      ),
                      Text(
                        [
                          S.nightsCount(r.nights),
                          if (r.sold > 0) S.soldPerNight(r.soldPerNight),
                        ].join(' · '),
                      ),
                      Working('${rm(r.average)} = ${r.working}'),
                    ],
                  ),
                ),
                Text(
                  rm(r.average),
                  style: text.titleMedium?.copyWith(
                    color: profitColour(context, r.average),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: r.average.abs() / maxAvg,
                minHeight: 7,
                color: profitColour(context, r.average),
                backgroundColor: Theme.of(context).colorScheme.outline,
              ),
            ),
            const SizedBox(height: 14),
          ],
          if (ranks.isNotEmpty) Working(S.bestSpotsHow),
        ]),
        section(S.trend, S.trendSub, [
          if (trend.working == null)
            const Text(S.trendEmpty)
          else ...[
            Text(
              '${trend.percent! >= 0 ? '▲' : '▼'} ${trend.percent!.abs()}%',
              style: text.headlineSmall,
            ),
            const SizedBox(height: 4),
            Working(trend.working!),
          ],
        ]),
        section(S.stockInUse, null, [
          if (stock.isEmpty) const Text(S.stockInUseEmpty),
          for (final s in stock) ...[
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.name, style: text.titleMedium),
                      Working(
                        '${S.stockPreview(rm(roundDiv(s.costSen, s.nights)), rm(s.costSen), s.nights)}'
                        ' · ${S.stockUsedOf(book.spread.nightsUsed['${s.id}'] ?? 0, s.nights)}',
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: S.delete,
                  icon: const Icon(Icons.close),
                  onPressed: () =>
                      ref.read(stallRepoProvider).deleteStock(s.id),
                ),
              ],
            ),
            LinearProgressIndicator(
              value: (book.spread.nightsUsed['${s.id}'] ?? 0) / s.nights,
              minHeight: 7,
              color: AppColors.gold,
              backgroundColor: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 14),
          ],
        ]),
      ],
    );
  }
}
