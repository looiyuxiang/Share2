import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/strings.dart';
import '../../app/usage.dart';
import '../../data/database.dart';
import '../../data/stall_repo.dart';
import '../../money/dates.dart';
import '../../money/sen.dart';
import '../../money/stall.dart';
import '../common/fields.dart';

Future<void> showStartSheet(BuildContext context) =>
    showFormSheet<void>(context, (_) => const _StartForm());

/// Pack up an open stall, or fix one that was packed up.
Future<void> showPackUpSheet(BuildContext context, Stall stall) =>
    showFormSheet<void>(context, (_) => _PackUpForm(stall: stall));

class _StartForm extends ConsumerStatefulWidget {
  const _StartForm();

  @override
  ConsumerState<_StartForm> createState() => _StartFormState();
}

class _StartFormState extends ConsumerState<_StartForm> {
  final _form = GlobalKey<FormState>();
  final _float = TextEditingController();
  final _fee = TextEditingController();
  final _runBy = TextEditingController();
  int? _placeId;
  bool _picked = false;
  bool _more = false;

  @override
  void dispose() {
    _float.dispose();
    _fee.dispose();
    _runBy.dispose();
    super.dispose();
  }

  void _pick(Place? p) => setState(() {
    _picked = true;
    _placeId = p?.id;
    _fee.text = p == null || p.feeSen == 0 ? '' : senText(p.feeSen);
  });

  Future<void> _start() async {
    if (!_form.currentState!.validate()) return;
    final now = ref.read(clockProvider)();
    final messenger = ScaffoldMessenger.of(context);
    await ref
        .read(stallRepoProvider)
        .startStall(
          night: nightDateFor(now),
          placeId: _placeId,
          floatStartSen: senOf(_float),
          feeSen: senOf(_fee),
          runBy: _runBy.text,
          now: now,
        );
    if (!mounted) return;
    ref.read(usageProvider).count(UsageEvent.nightStarted);
    Navigator.of(context).pop();
    messenger.showSnackBar(const SnackBar(content: Text(S.selamatBerniaga)));
  }

  @override
  Widget build(BuildContext context) {
    final snap = ref.watch(stallSnapshotProvider).value;
    final places = snap?.activePlaces ?? const <Place>[];
    if (!_picked && places.isNotEmpty) {
      // Default to the first place; the seller can change it.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_picked) _pick(places.first);
      });
    }
    final text = Theme.of(context).textTheme;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(S.startTitle, style: text.titleLarge),
          const SizedBox(height: 16),
          Text(S.wherePlace, style: text.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in places)
                ChoiceChip(
                  label: Text(p.name),
                  selected: _placeId == p.id,
                  onSelected: (_) => _pick(p),
                ),
              ChoiceChip(
                label: const Text(S.noPlace),
                selected: _picked && _placeId == null,
                onSelected: (_) => _pick(null),
              ),
            ],
          ),
          const SizedBox(height: 20),
          MoneyField(
            controller: _float,
            label: S.floatStart,
            helper: S.floatStartHelp,
            required: true,
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => setState(() => _more = !_more),
            icon: Icon(_more ? Icons.expand_less : Icons.expand_more),
            label: Text(_more ? S.less : S.more),
          ),
          if (_more) ...[
            MoneyField(controller: _fee, label: S.stallFee),
            const SizedBox(height: 16),
            TextFormField(
              controller: _runBy,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: S.runBy,
                hintText: S.runByHint,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
          ],
          const SizedBox(height: 8),
          MainButton(
            label: S.startSelling,
            icon: Icons.storefront,
            onPressed: _start,
          ),
        ],
      ),
    );
  }
}

class _PackUpForm extends ConsumerStatefulWidget {
  const _PackUpForm({required this.stall});
  final Stall stall;

  @override
  ConsumerState<_PackUpForm> createState() => _PackUpFormState();
}

class _PackUpFormState extends ConsumerState<_PackUpForm> {
  final _form = GlobalKey<FormState>();
  late final bool _editing = widget.stall.floatEndSen != null;
  late final _floatStart = TextEditingController(
    text: senText(widget.stall.floatStartSen),
  );
  late final _floatEnd = TextEditingController(
    text: _editing ? senText(widget.stall.floatEndSen!) : '',
  );
  late final _sold = TextEditingController(
    text: widget.stall.sold == 0 ? '' : '${widget.stall.sold}',
  );
  late final _fee = TextEditingController(
    text: widget.stall.feeSen == 0 ? '' : senText(widget.stall.feeSen),
  );
  late final _supplies = TextEditingController(
    text: widget.stall.cashForSuppliesSen == 0
        ? ''
        : senText(widget.stall.cashForSuppliesSen),
  );
  late final _taken = TextEditingController(
    text: widget.stall.cashTakenSen == 0
        ? ''
        : senText(widget.stall.cashTakenSen),
  );
  late bool _more = _editing;

  @override
  void dispose() {
    for (final c in [_floatStart, _floatEnd, _sold, _fee, _supplies, _taken]) {
      c.dispose();
    }
    super.dispose();
  }

  StallEntry get _entry => StallEntry(
    floatStart: parseSen(_floatStart.text) ?? widget.stall.floatStartSen,
    floatEnd: parseSen(_floatEnd.text),
    sold: countOf(_sold),
    fee: senOf(_fee),
    cashForSupplies: senOf(_supplies),
    cashTaken: senOf(_taken),
  );

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final repo = ref.read(stallRepoProvider);
    final now = ref.read(clockProvider)();
    if (_editing) {
      await repo.updateStall(
        widget.stall.copyWith(
          floatStartSen: senOf(_floatStart),
          floatEndSen: Value(senOf(_floatEnd)),
          sold: countOf(_sold),
          feeSen: senOf(_fee),
          cashForSuppliesSen: senOf(_supplies),
          cashTakenSen: senOf(_taken),
        ),
      );
    } else {
      await repo.packUp(
        stallId: widget.stall.id,
        floatEndSen: senOf(_floatEnd),
        sold: countOf(_sold),
        feeSen: senOf(_fee),
        cashForSuppliesSen: senOf(_supplies),
        cashTakenSen: senOf(_taken),
        now: now,
      );
      // The sample stall is only for looking around.
      if (mounted && !widget.stall.sample) {
        ref.read(usageProvider).count(UsageEvent.nightPackedUp);
      }
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: const Text(S.deleteStallAsk),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(S.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(S.delete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(stallRepoProvider).deleteStall(widget.stall.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final entry = _entry;
    void refresh(String _) => setState(() {});
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _editing ? S.editStallTitle : S.packUpTitle,
            style: text.titleLarge,
          ),
          const SizedBox(height: 16),
          if (_editing) ...[
            MoneyField(
              controller: _floatStart,
              label: S.floatStart,
              required: true,
              onChanged: refresh,
            ),
            const SizedBox(height: 16),
          ],
          MoneyField(
            controller: _floatEnd,
            label: S.floatEnd,
            helper: S.floatEndHelp,
            required: true,
            onChanged: refresh,
          ),
          const SizedBox(height: 16),
          CountField(controller: _sold, label: S.soldLabel, helper: S.soldHelp),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => setState(() => _more = !_more),
            icon: Icon(_more ? Icons.expand_less : Icons.expand_more),
            label: Text(_more ? S.less : S.more),
          ),
          if (_more) ...[
            MoneyField(controller: _fee, label: S.stallFee, onChanged: refresh),
            const SizedBox(height: 16),
            MoneyField(
              controller: _supplies,
              label: S.cashForSupplies,
              helper: S.cashForSuppliesHelp,
              onChanged: refresh,
            ),
            const SizedBox(height: 16),
            MoneyField(
              controller: _taken,
              label: S.cashTaken,
              helper: S.cashTakenHelp,
              onChanged: refresh,
            ),
            const SizedBox(height: 16),
          ],
          if (entry.packedUp) ...[
            Working(entry.cashWorking),
            const SizedBox(height: 16),
          ],
          MainButton(label: _editing ? S.save : S.packUp, onPressed: _save),
          if (_editing) ...[
            const SizedBox(height: 8),
            Center(
              child: TextButton.icon(
                onPressed: _delete,
                icon: const Icon(Icons.delete_outline),
                label: const Text(S.deleteStall),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
