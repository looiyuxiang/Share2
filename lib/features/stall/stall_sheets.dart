import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/strings.dart';
import '../../data/database.dart';
import '../../data/stall_repo.dart';
import '../../money/dates.dart';
import '../../money/sen.dart';
import '../../money/stall.dart';
import '../../money/tng_fee.dart';
import '../common/fields.dart';
import 'stall_book.dart';
import 'tng_choice.dart';

/// Every number of a stall that is packed up, to fix one. Without [counted]
/// it leaves out the amounts typed at pack up, right after they were given.
Future<void> showStallSheet(
  BuildContext context,
  Stall stall, {
  bool counted = true,
}) => showFormSheet<void>(
  context,
  (_) => _StallForm(stall: stall, counted: counted),
);

class _StallForm extends ConsumerStatefulWidget {
  const _StallForm({required this.stall, required this.counted});
  final Stall stall;
  final bool counted;

  @override
  ConsumerState<_StallForm> createState() => _StallFormState();
}

class _StallFormState extends ConsumerState<_StallForm> {
  final _form = GlobalKey<FormState>();
  late final NightQr _qrNow;
  late final _floatStart = TextEditingController(
    text: senText(widget.stall.floatStartSen),
  );
  late final _floatEnd = _amount(widget.stall.floatEndSen, keepZero: true);
  late final TextEditingController _qr;
  late final _sold = TextEditingController(
    text: widget.stall.sold == 0 ? '' : '${widget.stall.sold}',
  );
  late final _fee = _amount(widget.stall.feeSen);
  late final _supplies = _amount(widget.stall.cashForSuppliesSen);
  late final _taken = _amount(widget.stall.cashTakenSen);
  late final _goods = _amount(widget.stall.goodsCostSen);
  late bool _feeFromBox = widget.stall.feeFromBox;

  /// Only what was answered: an old night starts with nothing picked.
  TngAnswer? _tng;
  late final _runBy = TextEditingController(text: widget.stall.runBy);

  static TextEditingController _amount(int? sen, {bool keepZero = false}) =>
      TextEditingController(
        text: sen == null || (sen == 0 && !keepZero) ? '' : senText(sen),
      );

  @override
  void initState() {
    super.initState();
    final book = ref.read(stallBookProvider).value;
    _qrNow = book?.qrIn(parseNightKey(widget.stall.night)) ?? const NightQr();
    _qr = _amount(_qrNow.sen);
    _tng = book?.snap.tng[widget.stall.night];
  }

  @override
  void dispose() {
    for (final c in [
      _floatStart,
      _floatEnd,
      _qr,
      _sold,
      _fee,
      _supplies,
      _taken,
      _goods,
      _runBy,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  StallEntry get _entry => StallEntry(
    floatStart: parseSen(_floatStart.text) ?? widget.stall.floatStartSen,
    floatEnd: parseSen(_floatEnd.text),
    cashForSupplies: senOf(_supplies),
    cashTaken: senOf(_taken),
    fee: senOf(_fee),
    feeFromBox: _feeFromBox,
  );

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    // Cash sales below zero can't be right: show the working and keep the
    // sheet open to fix it.
    final entry = _entry;
    if (entry.packedUp && entry.cashSales < 0) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(S.cashBelowZeroTitle),
          content: Text(S.cashBelowZero(entry.cashWorking)),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(S.checkAgain),
            ),
          ],
        ),
      );
      return;
    }
    await ref
        .read(stallRepoProvider)
        .updateStall(
          widget.stall.copyWith(
            floatStartSen: senOf(_floatStart),
            floatEndSen: Value(senOf(_floatEnd)),
            sold: countOf(_sold),
            feeSen: senOf(_fee),
            cashForSuppliesSen: senOf(_supplies),
            cashTakenSen: senOf(_taken),
            goodsCostSen: senOf(_goods),
            feeFromBox: _feeFromBox && senOf(_fee) > 0,
            runBy: _runBy.text.trim(),
          ),
          qrTotalSen: widget.counted ? senOf(_qr) : null,
          tng: widget.counted ? _tng : null,
        );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(S.deleteStallAsk),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(S.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(S.delete),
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
    void refresh(String _) => setState(() {});
    final fields = [
      if (widget.counted) ...[
        MoneyField(
          controller: _floatEnd,
          label: S.floatEnd,
          helper: S.floatEndHelp,
          required: true,
          onChanged: refresh,
        ),
        MoneyField(
          controller: _qr,
          label: S.qrTotalLabel,
          helper: S.qrTotalHelp,
          check: (sen) => sen < _qrNow.payments
              ? S.qrTooLow(rm(_qrNow.payments))
              : tngTooMuch(_tng, sen),
        ),
        TngChoice(value: _tng, onChanged: (a) => setState(() => _tng = a)),
        MoneyField(
          controller: _supplies,
          label: S.cashForSupplies,
          helper: S.cashForSuppliesHelp,
          onChanged: refresh,
        ),
        MoneyField(
          controller: _goods,
          label: S.goodsCost,
          helper: S.goodsAskHelp,
        ),
      ],
      CountField(controller: _sold, label: S.soldLabel, helper: S.soldHelp),
      MoneyField(
        controller: _taken,
        label: S.cashTaken,
        helper: S.cashTakenHelp,
        onChanged: refresh,
      ),
      MoneyField(controller: _fee, label: S.stallFee, onChanged: refresh),
      if (senOf(_fee) > 0)
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: _feeFromBox,
          onChanged: (v) => setState(() => _feeFromBox = v ?? false),
          title: Text(S.feeFromBox(rm(senOf(_fee)))),
        ),
      MoneyField(
        controller: _floatStart,
        label: S.floatStart,
        required: true,
        onChanged: refresh,
      ),
      TextFormField(
        controller: _runBy,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          labelText: S.runBy,
          hintText: S.runByHint,
          border: const OutlineInputBorder(),
        ),
      ),
    ];
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(S.editStallTitle, style: text.titleLarge),
          for (final f in fields) ...[const SizedBox(height: 16), f],
          const SizedBox(height: 16),
          Working(_entry.cashWorking),
          const SizedBox(height: 16),
          MainButton(label: S.save, onPressed: _save),
          if (widget.counted) ...[
            const SizedBox(height: 8),
            Center(
              child: TextButton.icon(
                onPressed: _delete,
                icon: const Icon(Icons.delete_outline),
                label: Text(S.deleteStall),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
