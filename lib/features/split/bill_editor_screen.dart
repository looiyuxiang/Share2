import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/strings.dart';
import '../../app/usage.dart';
import '../../data/bill_repo.dart';
import '../../data/stall_repo.dart';
import '../../import/receipt_parser.dart';
import '../../money/dates.dart';
import '../../money/sen.dart';
import '../../money/split_bill.dart';
import '../common/bottom_action.dart';
import '../common/fields.dart';
import '../common/photo_text.dart';
import '../common/step_slide.dart';
import '../common/tiles.dart';
import 'bill_draft.dart';
import 'bill_items.dart';
import 'bill_people.dart';
import 'share_sheet.dart';

/// Splitting a bill, one page at a time: the receipt, who had what, who pays
/// what.
class BillEditorScreen extends ConsumerStatefulWidget {
  const BillEditorScreen({super.key});

  @override
  ConsumerState<BillEditorScreen> createState() => _BillEditorScreenState();
}

class _BillEditorScreenState extends ConsumerState<BillEditorScreen> {
  /// Bumped when the draft is replaced, so text fields reload their values.
  int _generation = 0;

  /// On the last page: who pays what.
  bool _shares = false;
  bool _saving = false;
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    ref.read(usageProvider).count(UsageEvent.billStarted);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  BillDraftNotifier get _n => ref.read(billDraftProvider.notifier);

  Future<void> _save(BillDraft d) async {
    setState(() => _saving = true);
    final now = ref.read(clockProvider)();
    final messenger = ScaffoldMessenger.of(context);
    final id = await ref
        .read(billRepoProvider)
        .save(d, date: dayOf(now), now: now);
    _n.startOver();
    if (!mounted) return;
    ref.read(usageProvider).count(UsageEvent.billSaved);
    messenger.showSnackBar(SnackBar(content: Text(S.billSaved)));
    context.pushReplacement('/split/bill/$id');
  }

  Future<void> _scan(PhotoFrom from) async {
    ref.read(usageProvider).count(UsageEvent.scanStarted);
    final rows = await readPhotoRows(context, ref, from);
    if (rows == null || !mounted) return;
    final scan = parseReceipt(rows);
    if (scan.items.isEmpty) {
      // A box, not a note at the bottom: right after the camera it was easy
      // to miss, and the seller thought nothing happened.
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          content: Text(S.noItemsFound),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(S.ok)),
          ],
        ),
      );
      return;
    }
    ref.read(usageProvider).count(UsageEvent.scanFinished);
    _replace(withScan(ref.read(billDraftProvider), scan));
  }

  /// A new bill in the editor: fields reload, and the list goes back to the
  /// top, where the receipt card says what to check.
  void _replace(BillDraft d) {
    setState(() {
      _generation++;
      _n.set(d);
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  /// Back from the shares goes to the items. Leaving keeps the bill, and says
  /// so.
  void _back(bool left) {
    if (!left) {
      setState(() => _shares = false);
    } else if (ref.read(billDraftProvider).items.isNotEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(S.billKept)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(billDraftProvider);
    final shares = _shares && d.canSave;
    return PopScope(
      canPop: !shares,
      onPopInvokedWithResult: (left, _) => _back(left),
      child: Scaffold(
        appBar: AppBar(
          title: Text(S.splitTitle),
          actions: [
            if (d.items.isNotEmpty)
              PopupMenuButton<void>(
                itemBuilder: (_) => [
                  PopupMenuItem(
                    onTap: () {
                      _n.startOver();
                      setState(() => _shares = false);
                      _replace(ref.read(billDraftProvider));
                    },
                    child: Text(S.startOver),
                  ),
                ],
              ),
          ],
        ),
        body: StepSlide(
          step: d.items.isEmpty ? 0 : (shares ? 2 : 1),
          child: d.items.isEmpty
              ? _start(context, d)
              : shares
              ? _SharesPage(
                  draft: d,
                  onBack: () => _back(false),
                  onSave: _saving ? null : () => _save(d),
                )
              : BillItemsPage(
                  draft: d,
                  generation: _generation,
                  scroll: _scroll,
                  onDone: () => setState(() => _shares = true),
                ),
        ),
      ),
    );
  }

  Widget _start(BuildContext context, BillDraft d) {
    final text = Theme.of(context).textTheme;
    final canRead = ref.watch(canReadPhotosProvider);
    return BottomActionPage(
      fromBottom: true,
      groups: [
        [
          Semantics(
            header: true,
            child: Text(S.splitStart, style: text.headlineSmall),
          ),
          const SizedBox(height: 4),
          Text(
            canRead ? S.splitStartHelp : S.photoOnlyInApp,
            style: text.bodyLarge,
          ),
          const SizedBox(height: 16),
        ],
        [
          TileGrid(
            oneInARow: true,
            tiles: [
              if (canRead)
                BigTile(
                  icon: Icons.image_outlined,
                  label: S.receiptFromGallery,
                  onTap: () => _scan(PhotoFrom.gallery),
                ),
              if (canRead)
                BigTile(
                  icon: Icons.edit_outlined,
                  label: S.typeItems,
                  onTap: () => showItemSheet(context, null),
                ),
              BigTile(
                icon: Icons.local_drink_outlined,
                label: S.quickSplit,
                onTap: () => context.pushReplacement('/split/quick'),
              ),
            ],
          ),
          Center(
            child: TextButton(
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: () => _replace(withSample(d)),
              child: Text(S.trySampleReceipt),
            ),
          ),
        ],
      ],
      action: !canRead
          ? MainButton(
              label: S.typeItems,
              icon: Icons.edit_outlined,
              onPressed: () => showItemSheet(context, null),
            )
          : MainButton(
              label: S.scanReceipt,
              icon: Icons.photo_camera_outlined,
              onPressed: () => _scan(PhotoFrom.camera),
            ),
    );
  }
}

/// Who pays what, with every line of the working, then Save.
class _SharesPage extends ConsumerWidget {
  const _SharesPage({
    required this.draft,
    required this.onBack,
    required this.onSave,
  });
  final BillDraft draft;
  final VoidCallback onBack;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = draft;
    final split = d.split;
    final n = ref.read(billDraftProvider.notifier);
    return PinnedAction(
      action: SideAndMain(
        side: OutlinedButton(
          style: bigOutlined(context),
          onPressed: onBack,
          child: Text(S.back),
        ),
        main: MainButton(label: S.saveBill, onPressed: onSave),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
        children: [
          Semantics(
            header: true,
            child: Text(
              S.whoPaysWhat,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: 12),
          PayerChoice(
            draft: d,
            onPicked: (id) => n.update((d) => d.copyWith(payerId: id)),
          ),
          const SizedBox(height: 12),
          for (final i in d.sharedByOne)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                S.onlyOneShares(d.person(i.taps.single).shownName, i.name),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          for (final s in split.payerLast) ShareCard(draft: d, share: s),
          const SizedBox(height: 4),
          Working(split.working),
          if (d.receiptCheck != null) Working(d.receiptCheck!),
          if (split.shares.any((s) => s.rounded)) Working(S.roundingNote),
          const SizedBox(height: 16),
          TextFormField(
            initialValue: d.title,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: S.billTitleLabel,
              hintText: S.billTitleHint,
              border: const OutlineInputBorder(),
            ),
            onChanged: (v) => n.update((d) => d.copyWith(title: v)),
          ),
        ],
      ),
    );
  }
}

/// One person's share: the amount, who they pay, and how it adds up.
class ShareCard extends StatelessWidget {
  const ShareCard({super.key, required this.draft, required this.share});
  final BillDraft draft;
  final PersonShare share;

  @override
  Widget build(BuildContext context) {
    final person = draft.person(share.personId);
    final payer = draft.person(draft.payerId);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LabelValue(
              person.shownName,
              rm(share.sen),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(
              share.isPayer
                  ? (person.isMe ? S.youPaidTheBill : S.paidTheBill)
                  : payer.isMe
                  ? S.paysYou
                  : S.pays(payer.shownName),
            ),
            const SizedBox(height: 8),
            ShareLines(share.lines),
          ],
        ),
      ),
    );
  }
}
