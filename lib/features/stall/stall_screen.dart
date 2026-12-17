import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/strings.dart';
import '../../data/stall_repo.dart';
import '../../money/dates.dart';
import '../../money/jadual.dart';
import '../../money/stall.dart';
import '../common/fields.dart';
import 'sample_stall.dart';
import 'stall_book.dart';
import 'stall_sheets.dart';
import 'stock_sheet.dart';

class StallScreen extends ConsumerWidget {
  const StallScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final book = ref.watch(stallBookProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          book.value?.snap.profile.stallName.isNotEmpty == true
              ? book.value!.snap.profile.stallName
              : S.stallTitle,
        ),
      ),
      body: SafeArea(
        child: book.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => const Center(child: Text(S.somethingWrong)),
          data: (b) => b.snap.profile.stallSetUp
              ? _Tonight(book: b)
              : const _SetupIntro(),
        ),
      ),
    );
  }
}

class _SetupIntro extends ConsumerWidget {
  const _SetupIntro();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(S.stallEmpty, style: text.headlineSmall),
                const SizedBox(height: 8),
                Text(S.stallEmptyHint, style: text.bodyLarge),
                const SizedBox(height: 20),
                MainButton(
                  label: S.setUpStall,
                  icon: Icons.storefront,
                  onPressed: () => context.push('/stall/setup'),
                ),
                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      await loadSampleStall(
                        ref.read(stallRepoProvider),
                        ref.read(clockProvider)(),
                      );
                      messenger.showSnackBar(
                        const SnackBar(content: Text(S.sampleLoaded)),
                      );
                    },
                    child: const Text(S.trySample),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Tonight extends ConsumerWidget {
  const _Tonight({required this.book});
  final StallBook book;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider)();
    final tonight = nightDateFor(now);
    final open = book.openStalls;
    final result = book.night(tonight);
    final packedTonight = result != null && result.packedUp;
    final toCheck = book.toCheck().length;
    final text = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (book.snap.hasSample) ...[
          _SampleBanner(),
          const SizedBox(height: 12),
        ],
        // The one main thing: tonight.
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final s in open) ...[
                  Text(
                    S.sellingAt(
                      book.placeName(s.placeId?.toString()),
                      timeLabel(s.startedAt),
                    ),
                    style: text.titleMedium,
                  ),
                  if (s.night != nightKey(tonight))
                    Text(
                      '${S.startedYesterday}: ${dayLabel(parseNightKey(s.night))}',
                    ),
                  const SizedBox(height: 12),
                  MainButton(
                    label: S.packUp,
                    icon: Icons.nightlight_round,
                    onPressed: () => showPackUpSheet(context, s),
                  ),
                  const SizedBox(height: 16),
                ],
                if (open.isEmpty && packedTonight)
                  _NightResultTile(
                    night: result,
                    onTap: () =>
                        context.push('/stall/night/${nightKey(tonight)}'),
                  ),
                if (open.isEmpty && !packedTonight) ...[
                  Text(S.readyTonight, style: text.headlineSmall),
                  if (_jadualLine(book, tonight) case final line?) ...[
                    const SizedBox(height: 4),
                    Text(line, style: text.bodyLarge),
                  ],
                  const SizedBox(height: 16),
                  MainButton(
                    label: S.startSelling,
                    icon: Icons.storefront,
                    onPressed: () => showStartSheet(context),
                  ),
                ],
                if (open.isNotEmpty || packedTonight)
                  TextButton.icon(
                    onPressed: () => showStartSheet(context),
                    icon: const Icon(Icons.add),
                    label: const Text(S.anotherStall),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Extra details, each one tap away.
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              if (toCheck > 0)
                ListTile(
                  leading: const Icon(Icons.help_outline),
                  title: Text(S.paymentsToCheck(toCheck)),
                  subtitle: const Text(S.paymentsToCheckHint),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/stall/qr'),
                )
              else
                ListTile(
                  leading: const Icon(Icons.qr_code_2),
                  title: const Text(S.qrPayments),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/stall/qr'),
                ),
              ListTile(
                leading: const Icon(Icons.qr_code),
                title: const Text(S.myQr),
                subtitle: const Text(S.myQrHint),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/stall/myqr'),
              ),
              ExpansionTile(
                leading: const Icon(Icons.history),
                title: const Text(S.lastNights),
                children: [
                  if (book.recent.isEmpty)
                    const ListTile(title: Text(S.noNightsYet)),
                  for (final n in book.recent.take(7))
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: AmountTile(
                        title: dayLabel(n.date),
                        subtitle: _where(book, n),
                        amount: profitText(n.profit),
                        amountColour: profitColour(context, n.profit),
                        onTap: () =>
                            context.push('/stall/night/${nightKey(n.date)}'),
                      ),
                    ),
                ],
              ),
              ListTile(
                leading: const Icon(Icons.insights),
                title: const Text(S.report),
                subtitle: const Text(S.reportHint),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/stall/report'),
              ),
              ListTile(
                leading: const Icon(Icons.inventory_2_outlined),
                title: const Text(S.boughtStock),
                subtitle: const Text(S.boughtStockHint),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showStockSheet(context),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// 'Malam ni: Taman Melati (tutup 11:00pm)', or null when tonight is not
  /// on the jadual.
  static String? _jadualLine(StallBook b, DateTime tonight) {
    final places = b.snap.placesOn(tonight);
    if (places.isEmpty) return null;
    return S.tonightOnJadual(
      places
          .map(
            (p) => p.closesAt == null
                ? p.name
                : '${p.name} (${S.closesAtText(clockText(p.closesAt!))})',
          )
          .join(', '),
    );
  }

  static String _where(StallBook b, NightResult n) {
    if (n.resting) return b.restLabel(n.date);
    return n.stalls
        .map((s) => b.placeName(s.entry.placeId))
        .where((p) => p.isNotEmpty)
        .join(' + ');
  }
}

/// Untung or Rugi, big, with its working right under it.
class _NightResultTile extends StatelessWidget {
  const _NightResultTile({required this.night, required this.onTap});
  final NightResult night;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colour = profitColour(context, night.profit);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colour.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              profitText(night.profit),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: colour,
                fontFamily: 'PlusJakartaSans',
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Working(night.working),
            const SizedBox(height: 4),
            Text(
              S.tapForWorking,
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _SampleBanner extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) => Card(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline),
              const SizedBox(width: 12),
              const Expanded(child: Text(S.sampleNote)),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                await ref.read(stallRepoProvider).clearSample();
                messenger.showSnackBar(
                  const SnackBar(content: Text(S.sampleCleared)),
                );
              },
              child: const Text(S.clearSample),
            ),
          ),
        ],
      ),
    ),
  );
}
