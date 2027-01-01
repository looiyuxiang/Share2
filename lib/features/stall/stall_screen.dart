import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/strings.dart';
import '../../data/lock_repo.dart';
import '../../data/qr_picture_repo.dart';
import '../../data/stall_repo.dart';
import '../../money/dates.dart';
import '../../money/sen.dart';
import '../../money/stall.dart';
import '../../money/tng_fee.dart';
import '../../online/online_saver.dart';
import '../common/bottom_action.dart';
import '../common/fields.dart';
import '../online/online_card.dart';
import 'my_qr_screen.dart';
import 'night_lines.dart';
import 'pack_up_screen.dart';
import 'sample_stall.dart';
import 'stall_book.dart';
import 'stall_more_sheet.dart';
import 'start_screen.dart';

/// Tonight, and only what it needs now: start, sell, or the result. The one
/// main button is always at the bottom.
class StallScreen extends ConsumerWidget {
  const StallScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final book = ref.watch(stallBookProvider);
    final name = book.value?.snap.profile.stallName ?? '';
    return Scaffold(
      appBar: AppBar(title: Text(name.isEmpty ? S.stallTitle : name)),
      body: book.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(S.somethingWrong)),
        data: (b) =>
            b.snap.profile.stallSetUp ? _Tonight(book: b) : const _SetupIntro(),
      ),
    );
  }
}

class _SetupIntro extends ConsumerWidget {
  const _SetupIntro();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    return BottomActionPage(
      fromBottom: true,
      action: MainButton(
        label: S.setUpStall,
        icon: Icons.storefront,
        onPressed: () => context.push('/stall/setup'),
      ),
      groups: [
        const [_LanguageChoice()],
        [
          const SizedBox(height: 20),
          Text(S.stallEmpty, style: text.headlineMedium),
          const SizedBox(height: 8),
          Text(S.stallEmptyHint, style: text.bodyLarge),
          const SizedBox(height: 20),
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () => loadSampleStall(
              ref.read(stallRepoProvider),
              ref.read(clockProvider)(),
            ),
            child: Text(S.trySample),
          ),
          // A new phone or a cleared browser: get the records back.
          if (ref.watch(canSaveOnlineProvider) &&
              ref.watch(onlineAccountProvider).value == null)
            TextButton(
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: () => context.push('/stall/online'),
              child: Text(S.haveAccount),
            ),
        ],
      ],
    );
  }
}

/// The first thing a new seller sees. After setup it lives in Me.
class _LanguageChoice extends ConsumerWidget {
  const _LanguageChoice();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(languageProvider);
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final l in Language.values)
          ChoiceChip(
            label: Text(l.ownName),
            selected: l == now,
            onSelected: (_) => ref.read(lockRepoProvider).setLanguage(l),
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
    final tonight = nightDateFor(ref.watch(clockProvider)());
    final result = book.night(tonight);
    if (book.openStalls.isNotEmpty) return _Selling(book: book);

    final toCheck = book.toCheck().length;
    // Not until the settings are read, so it never flashes up.
    final device = ref.watch(deviceSettingsProvider).value;
    final unsaved = device == null
        ? 0
        : book.nightsSinceBackup(device.lastBackupAt);
    final online = onlineNote(ref);
    final tng = book.tngMonth(tonight.year, tonight.month);
    final notes = [
      if (book.snap.hasSample) const _SampleBanner(),
      if (toCheck > 0)
        Card(
          margin: const EdgeInsets.only(bottom: 8),
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            minTileHeight: 56,
            leading: const Icon(Icons.help_outline),
            title: Text(S.paymentsToCheck(toCheck)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/stall/qr'),
          ),
        ),
      // Practice numbers are not worth an account.
      if (online != null && !book.snap.hasSample) OnlineCard(note: online),
      if (unsaved >= backupReminderNights && !ref.watch(canSaveOnlineProvider))
        Card(
          margin: const EdgeInsets.only(bottom: 8),
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            minTileHeight: 56,
            leading: const Icon(Icons.save_alt),
            title: Text(S.backupDue(unsaved)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/stall/backup'),
          ),
        ),
      if (tng.hasFee && tng.collected >= tngNearLimitSen)
        Card(
          margin: const EdgeInsets.only(bottom: 8),
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            minTileHeight: 56,
            leading: const Icon(Icons.percent),
            title: Text(S.tngThisMonth(rm(tng.collected), rm(tngFreeLimitSen))),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/stall/tng'),
          ),
        ),
      const _MoreButton(),
    ];
    if (result != null && result.packedUp) {
      return _Done(night: result, notes: notes);
    }
    final last = book.recent
        .where((n) => n.packedUp && n.date.isBefore(tonight))
        .firstOrNull;
    return StartBody(
      book: book,
      top: [
        if (last != null)
          Working(S.lastNightOut(dayLabel(last.date), profitText(last.profit))),
        const SizedBox(height: 8),
        ...notes,
      ],
    );
  }
}

/// Selling now: the QR for customers, big, and Pack up under the thumb.
class _Selling extends ConsumerWidget {
  const _Selling({required this.book});
  final StallBook book;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tonight = nightKey(nightDateFor(ref.watch(clockProvider)()));
    final picture = ref.watch(qrPictureProvider);
    final text = Theme.of(context).textTheme;
    return BottomActionPage(
      fromBottom: true, // the QR first, when it doesn't fit
      action: MainButton(
        label: S.packUp,
        icon: Icons.nightlight_round,
        onPressed: () => openPackUp(context, book),
      ),
      groups: [
        [
          for (final s in book.openStalls) ...[
            Text(
              S.sellingAt(book.stallName(s), timeLabel(s.startedAt)),
              style: text.titleLarge,
            ),
            if (s.night != tonight)
              Text(
                '${S.startedYesterday}: ${dayLabel(parseNightKey(s.night))}',
              ),
            const SizedBox(height: 8),
          ],
        ],
        [
          if (picture.value != null)
            QrPanel(
              picture: picture.value!,
              onTap: () => context.push('/stall/myqr'),
            )
          else if (picture.hasValue)
            Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => context.push('/stall/myqr'),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Icon(Icons.qr_code_2, size: 64),
                      const SizedBox(height: 8),
                      Text(S.addQrPicture, style: text.titleMedium),
                      const SizedBox(height: 4),
                      Text(S.noQrHint, textAlign: TextAlign.center),
                    ],
                  ),
                ),
              ),
            ),
        ],
        const [SizedBox(height: 8), _MoreButton()],
      ],
    );
  }
}

/// Packed up: the night's result.
class _Done extends StatelessWidget {
  const _Done({required this.night, required this.notes});
  final NightResult night;
  final List<Widget> notes;

  @override
  Widget build(BuildContext context) => BottomActionPage(
    action: OutlinedButton.icon(
      style: bigOutlined(context),
      onPressed: () => context.push('/stall/start'),
      icon: const Icon(Icons.add),
      label: Text(S.anotherStall, textAlign: TextAlign.center),
    ),
    groups: [
      [
        Text(
          S.addDoneTonight,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 12),
        NightHero(
          night: night,
          onTap: () => context.push('/stall/night/${nightKey(night.date)}'),
        ),
        const SizedBox(height: 12),
        ...notes,
      ],
    ],
  );
}

class _MoreButton extends StatelessWidget {
  const _MoreButton();

  @override
  Widget build(BuildContext context) => TextButton.icon(
    style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
    onPressed: () => showStallMore(context),
    icon: const Icon(Icons.expand_less),
    label: Text(S.stallMore, textAlign: TextAlign.center),
  );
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
              Expanded(child: Text(S.sampleNote)),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: ref.read(stallRepoProvider).clearSample,
              child: Text(S.clearSample),
            ),
          ),
        ],
      ),
    ),
  );
}
