import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/saved_text.dart';
import '../../app/strings.dart';
import '../../app/usage.dart';
import '../../data/bill_repo.dart';
import '../../data/stall_repo.dart';
import '../../money/dates.dart';
import '../../money/sen.dart';
import '../../import/receipt_parser.dart';
import '../common/fields.dart';
import '../common/photo_text.dart';
import 'bill_draft.dart';
import 'share_sheet.dart';

/// Colours for people's dots. Each dot also has the person's name for
/// screen readers, so colour is never the only signal.
const _dotColours = [
  Color(0xFF6B3FA0),
  Color(0xFFD4AF37),
  Color(0xFF178A55),
  Color(0xFFC62F45),
  Color(0xFF1F6FB2),
  Color(0xFFE08A1E),
  Color(0xFF0F8C8C),
  Color(0xFF8C5A2B),
];

Color personColour(BillDraft d, String id) {
  final i = d.people.indexWhere((p) => p.id == id);
  return _dotColours[(i < 0 ? 0 : i) % _dotColours.length];
}

class BillEditorScreen extends ConsumerStatefulWidget {
  const BillEditorScreen({super.key});

  @override
  ConsumerState<BillEditorScreen> createState() => _BillEditorScreenState();
}

class _BillEditorScreenState extends ConsumerState<BillEditorScreen> {
  /// Bumped when the draft is replaced, so text fields reload their values.
  int _generation = 0;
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
  void _update(BillDraft Function(BillDraft) f) => _n.update(f);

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
    final messenger = ScaffoldMessenger.of(context);
    ref.read(usageProvider).count(UsageEvent.scanStarted);
    final rows = await readPhotoRows(context, ref, from);
    if (rows == null || !mounted) return;
    final scan = parseReceipt(rows);
    if (scan.items.isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(S.noItemsFound)));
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

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(billDraftProvider);
    final split = d.split;
    final text = Theme.of(context).textTheme;
    final left = split.untapped.map(
      (u) => u.shared ? u.name : '${u.name} ×${u.unitsLeft}',
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(S.splitTitle),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'camera' || v == 'gallery') {
                _scan(v == 'camera' ? PhotoFrom.camera : PhotoFrom.gallery);
                return;
              }
              if (v == 'over') {
                _n.startOver();
                _replace(ref.read(billDraftProvider));
              }
              if (v == 'sample') _replace(withSample(d));
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'camera', child: Text(S.scanReceipt)),
              PopupMenuItem(
                value: 'gallery',
                child: Text(S.receiptFromGallery),
              ),
              PopupMenuItem(value: 'over', child: Text(S.startOver)),
              PopupMenuItem(value: 'sample', child: Text(S.trySampleReceipt)),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          controller: _scroll,
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              key: ValueKey('title$_generation'),
              initialValue: d.title,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: S.billTitleLabel,
                hintText: S.billTitleHint,
                border: const OutlineInputBorder(),
              ),
              onChanged: (v) => _update((d) => d.copyWith(title: v)),
            ),
            if (d.sampleReceipt) ...[
              const SizedBox(height: 12),
              const _SampleReceiptCard(),
            ],
            if (d.scan != null) ...[
              const SizedBox(height: 12),
              _ScanCard(draft: d, scan: d.scan!),
            ],
            const SizedBox(height: 20),
            Text(S.tappingFor, style: text.titleMedium),
            const SizedBox(height: 8),
            _PeopleChips(draft: d),
            if (d.people.length > 1) ...[
              const SizedBox(height: 4),
              Working(S.holdToRename),
            ],
            const SizedBox(height: 16),
            if (d.items.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(S.noItems),
                      const SizedBox(height: 12),
                      MainButton(
                        label: S.scanReceipt,
                        icon: Icons.photo_camera_outlined,
                        onPressed: () => _scan(PhotoFrom.camera),
                      ),
                      TextButton(
                        onPressed: () => _scan(PhotoFrom.gallery),
                        child: Text(S.receiptFromGallery),
                      ),
                      TextButton(
                        onPressed: () =>
                            context.pushReplacement('/split/quick'),
                        child: Text(S.quickSplit),
                      ),
                      TextButton(
                        onPressed: () => _replace(withSample(d)),
                        child: Text(S.trySampleReceipt),
                      ),
                    ],
                  ),
                ),
              ),
            for (final item in d.items) _ItemCard(draft: d, item: item),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => showItemSheet(context, null),
                icon: const Icon(Icons.add),
                label: Text(S.addItem),
              ),
            ),
            const SizedBox(height: 8),
            _ChargesCard(key: ValueKey('charges$_generation'), draft: d),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              key: ValueKey('payer${d.people.length}$_generation'),
              initialValue: d.payerId,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: S.whoPaid,
                border: const OutlineInputBorder(),
              ),
              items: [
                for (final p in d.people)
                  DropdownMenuItem(value: p.id, child: Text(p.shownName)),
              ],
              onChanged: (v) => _update((d) => d.copyWith(payerId: v)),
            ),
            const SizedBox(height: 24),
            Text(S.sharesTitle, style: text.headlineSmall),
            const SizedBox(height: 4),
            Working(
              split.shares.isEmpty
                  ? S.tapToSeeShares
                  : left.isNotEmpty
                  ? S.notTappedYet(left.join(', '))
                  : S.everythingTapped,
            ),
            for (final i in d.sharedByOne)
              Working(
                S.onlyOneShares(d.person(i.taps.single).shownName, i.name),
              ),
            if (d.receiptCheck != null) Working(d.receiptCheck!),
            if (split.billTotal > 0) Working(split.working),
            const SizedBox(height: 8),
            for (final share in split.shares)
              Card(
                child: ExpansionTile(
                  leading: CircleAvatar(
                    radius: 8,
                    backgroundColor: personColour(d, share.personId),
                  ),
                  title: LabelValue(
                    d.person(share.personId).shownName,
                    rm(share.sen),
                  ),
                  subtitle: Text(
                    share.isPayer
                        ? S.paidTheBill
                        : S.pays(d.person(d.payerId).shownName),
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  children: [
                    for (final l in share.lines)
                      SizedBox(
                        width: double.infinity,
                        child: LabelValue(workingLabel(l.label), rm(l.sen)),
                      ),
                  ],
                ),
              ),
            if (split.shares.isNotEmpty) ...[
              const SizedBox(height: 4),
              Working(S.roundingNote),
            ],
            const SizedBox(height: 20),
            MainButton(
              label: S.saveBill,
              onPressed: d.canSave && !_saving ? () => _save(d) : null,
            ),
            if (!d.canSave && d.items.isNotEmpty) ...[
              const SizedBox(height: 6),
              Center(child: Working(S.tapAllFirst)),
            ],
          ],
        ),
      ),
    );
  }
}

/// What was read from the photo, and what to check.
class _ScanCard extends StatelessWidget {
  const _ScanCard({required this.draft, required this.scan});
  final BillDraft draft;
  final ReceiptScan scan;

  @override
  Widget build(BuildContext context) {
    final items = draft.split.food;
    final sub = scan.subtotalSen;
    final total = scan.totalSen;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              S.scannedTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(S.scannedCheck),
            if (sub != null && sub != items) ...[
              const SizedBox(height: 8),
              Working(S.itemsVsSubtotal(rm(items), rm(sub))),
            ],
            if (scan.roundingSen != 0 && total != null) ...[
              const SizedBox(height: 8),
              Working(
                S.roundingLeftOut(
                  rm(scan.roundingSen, sign: true),
                  rm(total - scan.roundingSen),
                ),
              ),
            ],
            if (scan.unread.isNotEmpty)
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text(S.notReadRows(scan.unread.length)),
                expandedCrossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final r in scan.unread)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(r),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _SampleReceiptCard extends StatelessWidget {
  const _SampleReceiptCard();

  @override
  Widget build(BuildContext context) {
    final t = sampleTotals();
    final mono = Theme.of(context).textTheme.bodyMedium;
    return Card(
      child: ExpansionTile(
        title: Text(S.sampleReceipt),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Text(sampleShop, style: Theme.of(context).textTheme.titleMedium),
          const Divider(),
          for (final (name, price, qty) in sampleItems)
            SizedBox(
              width: double.infinity,
              child: LabelValue(
                '$qty x $name @ ${senText(price)}',
                senText(price * qty),
              ),
            ),
          const Divider(),
          SizedBox(
            width: double.infinity,
            child: LabelValue(S.subtotal, senText(t.food)),
          ),
          SizedBox(
            width: double.infinity,
            child: LabelValue('${S.serviceCharge} 10%', senText(t.service)),
          ),
          SizedBox(
            width: double.infinity,
            child: LabelValue('SST 6%', senText(t.sst)),
          ),
          const Divider(),
          SizedBox(
            width: double.infinity,
            child: LabelValue(
              S.receiptTotalLine,
              'RM ${senText(t.total)}',
              style: mono?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _PeopleChips extends ConsumerWidget {
  const _PeopleChips({required this.draft});
  final BillDraft draft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.read(billDraftProvider.notifier);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final p in draft.people)
          // One node for screen readers: the name, tap to choose, hold to
          // rename or remove.
          MergeSemantics(
            child: Semantics(
              onLongPressHint: S.renameOrRemove,
              child: GestureDetector(
                onLongPress: () => _personMenu(context, ref, p),
                child: ChoiceChip(
                  avatar: CircleAvatar(
                    backgroundColor: personColour(draft, p.id),
                  ),
                  label: Text(p.shownName),
                  selected: draft.tapperId == p.id,
                  onSelected: (_) =>
                      n.update((d) => d.copyWith(tapperId: p.id)),
                ),
              ),
            ),
          ),
        ActionChip(
          avatar: const Icon(Icons.person_add_alt),
          label: Text(S.addFriend),
          onPressed: () => _addFriend(context, ref),
        ),
      ],
    );
  }

  Future<void> _addFriend(BuildContext context, WidgetRef ref) async {
    final name = await askFriendName(context, ref, draft);
    if (name != null) {
      ref.read(billDraftProvider.notifier).update((d) => d.addPerson(name));
    }
  }

  Future<void> _personMenu(
    BuildContext context,
    WidgetRef ref,
    DraftPerson p,
  ) async {
    final n = ref.read(billDraftProvider.notifier);
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: Text(S.rename),
              onTap: () => Navigator.pop(ctx, 'rename'),
            ),
            if (!p.isMe)
              ListTile(
                leading: const Icon(Icons.person_remove_outlined),
                title: Text(S.remove),
                onTap: () => Navigator.pop(ctx, 'remove'),
              ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    if (choice == 'remove') n.update((d) => d.removePerson(p.id));
    if (choice == 'rename') {
      final name = await _askName(context, S.rename, p.shownName, const []);
      if (name != null && name.trim().isNotEmpty) {
        n.update((d) => d.renamePerson(p.id, name));
      }
    }
  }
}

/// Asks for a new friend's name, offering friends from earlier bills who are
/// not on [draft] yet. Null when nothing was typed.
Future<String?> askFriendName(
  BuildContext context,
  WidgetRef ref,
  BillDraft draft,
) async {
  final onBill = draft.people.map((p) => p.name.toLowerCase()).toSet();
  final known = ref
      .read(knownFriendsProvider)
      .where((n) => !onBill.contains(n.toLowerCase()))
      .take(8)
      .toList();
  final name = await _askName(context, S.addFriend, '', known);
  return name == null || name.trim().isEmpty ? null : name.trim();
}

Future<String?> _askName(
  BuildContext context,
  String title,
  String initial,
  List<String> suggestions,
) {
  final c = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: c,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: S.friendName),
              onSubmitted: (v) => Navigator.pop(ctx, v),
            ),
            if (suggestions.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in suggestions)
                    ActionChip(
                      label: Text(s),
                      onPressed: () => Navigator.pop(ctx, s),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(S.cancel)),
        TextButton(
          onPressed: () => Navigator.pop(ctx, c.text),
          child: Text(S.save),
        ),
      ],
    ),
  );
}

class _ItemCard extends ConsumerWidget {
  const _ItemCard({required this.draft, required this.item});
  final BillDraft draft;
  final DraftItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.read(billDraftProvider.notifier);
    final text = Theme.of(context).textTheme;
    final mine = item.tapsBy(draft.tapperId);
    Widget dot(String? personId) => Padding(
      padding: const EdgeInsets.only(right: 4, bottom: 4),
      child: CircleAvatar(
        radius: 9,
        backgroundColor: personId == null
            ? Theme.of(context).colorScheme.outline
            : personColour(draft, personId),
      ),
    );
    final names = item.taps.map((t) => draft.person(t).shownName).join(', ');

    return Card(
      color: item.full
          ? Theme.of(
              context,
            ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.4)
          : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  button: true,
                  label:
                      '${item.name}, ${rm(item.totalSen)}. '
                      '${item.shared ? S.sharedBy(item.taps.length) : S.unitsLeft(item.qty - item.taps.length)}. $names',
                  excludeSemantics: true,
                  child: InkWell(
                    onTap: () => n.update((d) => d.tap(item.id)),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.name, style: text.titleMedium),
                          Text(
                            item.qty > 1
                                ? '${rm(item.priceSen)} × ${item.qty} = ${rm(item.totalSen)}'
                                : rm(item.priceSen),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              for (final t in item.taps) dot(t),
                              if (!item.shared)
                                for (
                                  var i = item.taps.length;
                                  i < item.qty;
                                  i++
                                )
                                  dot(null),
                              const SizedBox(width: 4),
                              Text(
                                item.shared
                                    ? S.sharedBy(item.taps.length)
                                    : S.unitsLeft(item.qty - item.taps.length),
                                style: text.labelMedium,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: TextButton.icon(
                    onPressed: () => showShareSheet(context, item),
                    icon: const Icon(Icons.group_outlined),
                    label: Text(
                      item.shared && item.taps.isNotEmpty
                          ? S.changeSharers
                          : S.shareItem,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              IconButton(
                tooltip: S.untapOne,
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: mine > 0
                    ? () => n.update((d) => d.untap(item.id))
                    : null,
              ),
              IconButton(
                tooltip: S.editItem,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => showItemSheet(context, item),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Add an item, or edit one ([item] not null).
Future<void> showItemSheet(BuildContext context, DraftItem? item) =>
    showFormSheet<void>(context, (_) => _ItemForm(item: item));

class _ItemForm extends ConsumerStatefulWidget {
  const _ItemForm({this.item});
  final DraftItem? item;

  @override
  ConsumerState<_ItemForm> createState() => _ItemFormState();
}

class _ItemFormState extends ConsumerState<_ItemForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.item?.name ?? '');
  late final _price = TextEditingController(
    text: widget.item == null ? '' : senText(widget.item!.priceSen),
  );
  late final _qty = TextEditingController(text: '${widget.item?.qty ?? 1}');
  late bool _shared = widget.item?.shared ?? false;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _qty.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final n = ref.read(billDraftProvider.notifier);
    final name = _name.text.trim().isEmpty ? S.itemName : _name.text;
    final qty = countOf(_qty);
    if (widget.item == null) {
      n.update(
        (d) => d.addItem(
          name: name,
          priceSen: senOf(_price),
          qty: qty,
          shared: _shared,
        ),
      );
    } else {
      n.update(
        (d) => d.updateItem(
          widget.item!.id,
          name: name,
          priceSen: senOf(_price),
          qty: qty,
          shared: _shared,
        ),
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.item == null ? S.addItem : S.editItem,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _name,
          autofocus: widget.item == null,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: S.itemName,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        MoneyField(controller: _price, label: S.itemPrice, required: true),
        const SizedBox(height: 16),
        CountField(controller: _qty, label: S.itemQty, required: true, min: 1),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(S.sharedDish),
          value: _shared,
          onChanged: (v) => setState(() => _shared = v),
        ),
        const SizedBox(height: 8),
        MainButton(label: S.save, onPressed: _save),
        if (widget.item != null)
          Center(
            child: TextButton.icon(
              onPressed: () {
                ref
                    .read(billDraftProvider.notifier)
                    .update((d) => d.removeItem(widget.item!.id));
                Navigator.of(context).pop();
              },
              icon: const Icon(Icons.delete_outline),
              label: Text(S.removeItem),
            ),
          ),
      ],
    ),
  );
}

class _ChargesCard extends ConsumerStatefulWidget {
  const _ChargesCard({super.key, required this.draft});
  final BillDraft draft;

  @override
  ConsumerState<_ChargesCard> createState() => _ChargesCardState();
}

class _ChargesCardState extends ConsumerState<_ChargesCard> {
  late final _service = TextEditingController(text: _start(service: true));
  late final _sst = TextEditingController(text: _start(service: false));
  late final _total = TextEditingController(
    text: widget.draft.receiptTotalSen == null
        ? ''
        : senText(widget.draft.receiptTotalSen!),
  );

  String _start({required bool service}) {
    final d = widget.draft;
    final v = d.mode == ChargeMode.amounts
        ? (service ? d.serviceSen : d.sstSen)
        : (service ? d.serviceBp : d.sstBp);
    return v == 0 ? '' : senText(v);
  }

  @override
  void dispose() {
    _service.dispose();
    _sst.dispose();
    _total.dispose();
    super.dispose();
  }

  /// Rates are read like amounts: "6" → 600 basis points (6%).
  void _push() {
    final n = ref.read(billDraftProvider.notifier);
    final s = parseSen(_service.text) ?? 0, t = parseSen(_sst.text) ?? 0;
    final total = parseSen(_total.text);
    n.update(
      (d) => d.mode == ChargeMode.amounts
          ? d.copyWith(serviceSen: s, sstSen: t, receiptTotalSen: () => total)
          : d.copyWith(serviceBp: s, sstBp: t, receiptTotalSen: () => total),
    );
  }

  void _switch(ChargeMode m) {
    _service.clear();
    _sst.clear();
    ref
        .read(billDraftProvider.notifier)
        .update(
          (d) => d.copyWith(
            mode: m,
            serviceSen: 0,
            sstSen: 0,
            serviceBp: 0,
            sstBp: 0,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.draft;
    final amounts = d.mode == ChargeMode.amounts;
    final ch = d.split;
    Widget rateField(TextEditingController c, String label) => TextFormField(
      controller: c,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: InputDecoration(
        labelText: label,
        suffixText: '%',
        border: const OutlineInputBorder(),
      ),
      validator: (v) =>
          v == null || v.isEmpty || parseSen(v) != null ? null : S.rateHint,
      onChanged: (_) => _push(),
    );
    return Card(
      child: ExpansionTile(
        title: Text(S.chargesTitle),
        subtitle: ch.service + ch.sst > 0
            ? Text('${rm(ch.service)} + ${rm(ch.sst)}')
            : null,
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          ChoiceWrap<ChargeMode>(
            options: [
              (ChargeMode.amounts, S.chargesAmounts),
              (ChargeMode.rates, S.chargesRates),
            ],
            selected: d.mode,
            onSelected: _switch,
          ),
          const SizedBox(height: 16),
          if (amounts) ...[
            MoneyField(
              controller: _service,
              label: S.serviceAmount,
              onChanged: (_) => _push(),
            ),
            const SizedBox(height: 12),
            MoneyField(
              controller: _sst,
              label: S.sstAmount,
              onChanged: (_) => _push(),
            ),
          ] else ...[
            rateField(_service, S.serviceRate),
            const SizedBox(height: 12),
            rateField(_sst, S.sstRate),
          ],
          const SizedBox(height: 12),
          MoneyField(
            controller: _total,
            label: S.receiptTotal,
            onChanged: (_) => _push(),
          ),
          const SizedBox(height: 8),
          Working(amounts ? S.chargesHowAmounts : S.chargesHowRates),
        ],
      ),
    );
  }
}
