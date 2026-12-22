import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/strings.dart';
import '../../app/usage.dart';
import '../../data/database.dart';
import '../../data/stall_repo.dart';
import '../../money/dates.dart';
import '../../money/jadual.dart';
import '../../money/sen.dart';
import '../common/bottom_action.dart';
import '../common/fields.dart';
import '../common/money_pad.dart';
import 'stall_book.dart';

/// Start selling as its own page: from +, or for another stall tonight.
class StartScreen extends ConsumerWidget {
  const StartScreen({super.key, this.night});

  /// An earlier night you forgot to start; null = tonight.
  final DateTime? night;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final book = ref.watch(stallBookProvider).value;
    final tonight = nightDateFor(ref.watch(clockProvider)());
    final another = book?.rows.containsKey(night ?? tonight) ?? false;
    return Scaffold(
      appBar: AppBar(
        title: night != null
            ? Text('${S.addMissedNight}: ${dayLabel(night!)}')
            : another
            ? Text(S.anotherStall)
            : null,
      ),
      body: book == null
          ? const Center(child: CircularProgressIndicator())
          : StartBody(book: book, askWho: true, night: night),
    );
  }
}

/// Place, fee and starting cash are filled in from last time, so starting a
/// night is one tap on the gold button.
class StartBody extends ConsumerStatefulWidget {
  const StartBody({
    super.key,
    required this.book,
    this.top = const [],
    this.askWho = false,
    this.night,
  });
  final StallBook book;

  /// An earlier night you forgot to start: it goes straight on to pack up.
  /// Null = tonight.
  final DateTime? night;

  /// Shown above the two rows, away from the thumb.
  final List<Widget> top;

  /// Also asks who runs it, when it may not be you.
  final bool askWho;

  @override
  ConsumerState<StartBody> createState() => _StartBodyState();
}

class _StartBodyState extends ConsumerState<StartBody> {
  /// Set once the seller picks; until then the guess from last time shows.
  ({int? id})? _placePick;
  int? _floatTyped;
  final _runBy = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _runBy.dispose();
    super.dispose();
  }

  Future<void> _start({
    required DateTime night,
    required Place? place,
    required int? floatSen,
  }) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final float = floatSen ?? await _askFloat(null, S.startSelling);
      if (float == null || !mounted) return;
      final earlier = widget.night;
      final id = await ref
          .read(stallRepoProvider)
          .startStall(
            night: night,
            placeId: place?.id,
            floatStartSen: float,
            feeSen: place?.feeSen ?? 0,
            runBy: _runBy.text,
            // An earlier night: when the pasar usually opens.
            now: earlier == null
                ? ref.read(clockProvider)()
                : DateTime(earlier.year, earlier.month, earlier.day, 18),
          );
      if (!mounted) return;
      ref.read(usageProvider).count(UsageEvent.nightStarted);
      if (earlier == null) {
        context.go('/stall');
      } else {
        context.pushReplacement('/packup/$id');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<int?> _askFloat(int? now, String nextLabel) => askMoney(
    context,
    title: S.floatAsk,
    help: S.floatStartHelp,
    typed: now == null ? '' : senText(now),
    nextLabel: nextLabel,
  );

  Future<void> _changeFloat(int? now) async {
    final sen = await _askFloat(now, S.save);
    if (sen != null && mounted) setState(() => _floatTyped = sen);
  }

  Future<void> _changePlace(Place? now) async {
    final places = widget.book.snap.activePlaces;
    final pick = await showFormSheet<({int? id, bool add})>(
      context,
      (ctx) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(S.wherePlace, style: Theme.of(ctx).textTheme.titleLarge),
          const SizedBox(height: 8),
          for (final p in places)
            _PlaceTile(
              title: p.name,
              note: S.feeLine(rm(p.feeSen)),
              selected: p.id == now?.id,
              onTap: () => Navigator.pop(ctx, (id: p.id, add: false)),
            ),
          _PlaceTile(
            title: S.noPlace,
            selected: now == null,
            onTap: () => Navigator.pop(ctx, (id: null, add: false)),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            style: bigOutlined(ctx),
            onPressed: () => Navigator.pop(ctx, (id: null, add: true)),
            icon: const Icon(Icons.add),
            label: Text(S.newPlace),
          ),
        ],
      ),
    );
    if (pick == null || !mounted) return;
    if (!pick.add) {
      setState(() => _placePick = (id: pick.id));
      return;
    }
    await context.push('/stall/setup');
    // The place just added is the one they want.
    final before = {for (final p in places) p.id};
    final added = (await ref.read(stallRepoProvider).load()).activePlaces.where(
      (p) => !before.contains(p.id),
    );
    if (mounted && added.isNotEmpty) {
      setState(() => _placePick = (id: added.last.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final night = widget.night ?? nightDateFor(ref.watch(clockProvider)());
    final guess = widget.book.startGuess(night);
    final pick = _placePick;
    final picked = widget.book.snap.activePlaces.where((p) => p.id == pick?.id);
    // A picked place can be gone, if it was taken off the list since.
    final place = pick != null && (pick.id == null || picked.isNotEmpty)
        ? picked.firstOrNull
        : guess.place;
    final float = _floatTyped ?? guess.floatSen;
    final text = Theme.of(context).textTheme;
    return BottomActionPage(
      fromBottom: true,
      action: MainButton(
        label: S.startSelling,
        icon: Icons.storefront,
        onPressed: _busy
            ? null
            : () => _start(night: night, place: place, floatSen: float),
      ),
      groups: [
        widget.top,
        [
          const SizedBox(height: 16),
          Text(S.readyTonight, style: text.headlineSmall),
          if (jadualLine(widget.book, night) case final line?) ...[
            const SizedBox(height: 4),
            Text(line, style: text.bodyLarge),
          ],
          const SizedBox(height: 12),
          Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                _ChangeRow(
                  icon: Icons.place_outlined,
                  title: place?.name ?? S.noPlace,
                  note: S.feeLine(rm(place?.feeSen ?? 0)),
                  onTap: () => _changePlace(place),
                ),
                const Divider(height: 1),
                _ChangeRow(
                  icon: Icons.payments_outlined,
                  title: float == null ? S.floatAsk : S.startWith(rm(float)),
                  note: float == null
                      ? S.floatStartHelp
                      : _floatTyped == null
                      ? S.floatSame
                      : S.floatSet,
                  onTap: () => _changeFloat(float),
                ),
                if (widget.askWho) ...[
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextField(
                      controller: _runBy,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        labelText: S.runBy,
                        hintText: S.runByHint,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// A remembered answer. The whole row is the button that changes it.
class _ChangeRow extends StatelessWidget {
  const _ChangeRow({
    required this.icon,
    required this.title,
    required this.note,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final change = Text(
      S.change,
      style: text.labelLarge?.copyWith(color: scheme.primary),
    );
    // At large text "Change" goes under the words instead of squeezing them.
    final big = MediaQuery.textScalerOf(context).scale(16) > 22;
    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 80),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(icon, color: scheme.primary),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(title, style: text.titleMedium),
                      Working(note),
                      if (big) change,
                    ],
                  ),
                ),
                if (!big) ...[const SizedBox(width: 12), change],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlaceTile extends StatelessWidget {
  const _PlaceTile({
    required this.title,
    this.note,
    required this.selected,
    required this.onTap,
  });
  final String title;
  final String? note;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    minTileHeight: 64,
    contentPadding: const EdgeInsets.symmetric(horizontal: 8),
    leading: Icon(
      selected ? Icons.radio_button_checked : Icons.radio_button_off,
    ),
    selected: selected,
    title: Text(title),
    subtitle: note == null ? null : Text(note!),
    onTap: onTap,
  );
}

/// "Tonight: Taman Melati (closes 11:00pm)", or null when [night] is not on
/// the weekly schedule.
String? jadualLine(StallBook b, DateTime night) {
  final places = b.snap.placesOn(night);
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
