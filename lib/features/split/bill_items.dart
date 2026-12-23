import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../import/receipt_parser.dart';
import '../../money/sen.dart';
import '../common/bottom_action.dart';
import '../common/fields.dart';
import 'bill_draft.dart';
import 'bill_people.dart';
import 'share_sheet.dart';

/// Pick a name, tap what they had. The names and the main button stay at the
/// bottom, so one thumb does it all.
class BillItemsPage extends ConsumerStatefulWidget {
  const BillItemsPage({
    super.key,
    required this.draft,
    required this.generation,
    required this.scroll,
    required this.onDone,
  });
  final BillDraft draft;

  /// Changes when the whole bill is replaced, so text fields reload.
  final int generation;
  final ScrollController scroll;
  final VoidCallback onDone;

  @override
  ConsumerState<BillItemsPage> createState() => _BillItemsPageState();
}

class _BillItemsPageState extends ConsumerState<BillItemsPage> {
  /// The item just tapped that has none left: it says so until the next tap.
  String? _full;

  void _tap(DraftItem item) {
    final n = ref.read(billDraftProvider.notifier);
    final none =
        item.full && item.qty > 1 && widget.draft.tapperId != everyoneId;
    setState(() => _full = none ? item.id : null);
    if (!none) n.update((d) => d.tap(item.id));
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.draft;
    final text = Theme.of(context).textTheme;
    final left = d.tapsLeft;
    return PinnedAction(
      action: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Many friends scroll here, so the items keep most of the screen.
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.25,
            ),
            child: SingleChildScrollView(child: PeopleChips(draft: d)),
          ),
          const SizedBox(height: 8),
          MainButton(
            label: left > 0 ? S.itemsLeft(left) : S.seeShares,
            icon: Icons.arrow_forward,
            onPressed: d.canSave ? widget.onDone : null,
          ),
        ],
      ),
      child: ListView(
        controller: widget.scroll,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
        children: [
          Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              d.tapperId == everyoneId
                  ? S.tapWhatShared
                  : d.tapperId == meId
                  ? S.tapWhatYouHad
                  : S.tapWhatHad(d.person(d.tapperId).shownName),
              style: text.headlineSmall,
            ),
          ),
          const SizedBox(height: 4),
          Working(S.tapHelp),
          const SizedBox(height: 12),
          if (d.sampleReceipt) const SampleReceiptCard(),
          if (d.scan != null) ScanCard(draft: d, scan: d.scan!),
          for (final item in d.items)
            _ItemRow(
              draft: d,
              item: item,
              full: _full == item.id && item.full,
              onTap: () => _tap(item),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: () => showItemSheet(context, null),
              icon: const Icon(Icons.add),
              label: Text(S.addItem),
            ),
          ),
          _ChargesCard(key: ValueKey('charges${widget.generation}'), draft: d),
          if (d.people.length > 1) ...[
            const SizedBox(height: 8),
            Working(S.holdToRename),
          ],
        ],
      ),
    );
  }
}

/// One line of the receipt: tap it for the person picked. It is coloured when
/// that person has it, and always says in words who does.
class _ItemRow extends ConsumerWidget {
  const _ItemRow({
    required this.draft,
    required this.item,
    required this.full,
    required this.onTap,
  });
  final BillDraft draft;
  final DraftItem item;
  final bool full;
  final VoidCallback onTap;

  /// "Ali, Me · shared by 2", "Ali 1, Me 2 · 1 left" or "Nobody yet".
  String get _who {
    final names = [
      for (final p in draft.people)
        if (item.tapsBy(p.id) case final n when n > 0)
          item.qty > 1 && !item.shared ? '${p.shownName} $n' : p.shownName,
    ];
    final left = item.shared ? 0 : item.qty - item.taps.length;
    return [
      names.isEmpty ? S.nobodyYet : names.join(', '),
      if (item.shared) S.sharedBy(item.taps.length),
      if (item.qty > 1 && left > 0) S.unitsLeft(left),
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final colours = Theme.of(context).extension<MoneyColors>()!;
    final all = draft.tapperId == everyoneId;
    final mine = item.tapsBy(draft.tapperId);
    final on = all ? item.shared : mine > 0;
    final price = item.qty > 1
        ? '${rm(item.priceSen)} × ${item.qty} = ${rm(item.totalSen)}'
        : rm(item.totalSen);
    final note = full ? S.allTaken(item.qty) : _who;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      color: on
          ? Color.alphaBlend(
              scheme.secondary.withValues(alpha: 0.22),
              scheme.surfaceContainer,
            )
          : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: on ? scheme.primary : scheme.outline,
          width: on ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              selected: on,
              liveRegion: full,
              label: '${item.name}, $price. $note',
              excludeSemantics: true,
              onTap: onTap,
              child: InkWell(
                onTap: onTap,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 64),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 4, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(item.name, style: text.titleMedium),
                        Text(price),
                        Text(
                          note,
                          style: text.bodyMedium?.copyWith(
                            color: full
                                ? colours.rugi
                                : on
                                ? scheme.onSurface
                                : colours.mute,
                            fontWeight: full ? FontWeight.w600 : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (item.qty > 1 && !item.shared && mine > 0)
            IconButton(
              tooltip: S.untapOne,
              icon: const Icon(Icons.remove_circle_outline),
              onPressed: () => ref
                  .read(billDraftProvider.notifier)
                  .update((d) => d.untap(item.id)),
            ),
          IconButton(
            tooltip: S.editItem,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => showItemSheet(context, item),
          ),
        ],
      ),
    );
  }
}

/// What was read from the photo, and what to check.
class ScanCard extends StatelessWidget {
  const ScanCard({super.key, required this.draft, required this.scan});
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

class SampleReceiptCard extends StatelessWidget {
  const SampleReceiptCard({super.key});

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
      n.update((d) => d.addItem(name: name, priceSen: senOf(_price), qty: qty));
    } else {
      n.update(
        (d) => d.updateItem(
          widget.item!.id,
          name: name,
          priceSen: senOf(_price),
          qty: qty,
          shared: widget.item!.shared,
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
        const SizedBox(height: 8),
        MainButton(label: S.save, onPressed: _save),
        if (widget.item case final item?) ...[
          const SizedBox(height: 4),
          TextButton.icon(
            onPressed: () {
              final page = Navigator.of(context).context;
              Navigator.of(context).pop();
              showShareSheet(page, item);
            },
            icon: const Icon(Icons.group_outlined),
            label: Text(item.shared ? S.changeSharers : S.shareItem),
          ),
          TextButton.icon(
            onPressed: () {
              ref
                  .read(billDraftProvider.notifier)
                  .update((d) => d.removeItem(item.id));
              Navigator.of(context).pop();
            },
            icon: const Icon(Icons.delete_outline),
            label: Text(S.removeItem),
          ),
        ],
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
