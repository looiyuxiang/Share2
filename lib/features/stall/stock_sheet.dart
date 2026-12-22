import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/strings.dart';
import '../../app/usage.dart';
import '../../data/stall_repo.dart';
import '../../money/dates.dart';
import '../../money/sen.dart';
import '../common/fields.dart';

Future<void> showStockSheet(BuildContext context) =>
    showFormSheet<void>(context, (_) => const _StockForm());

class _StockForm extends ConsumerStatefulWidget {
  const _StockForm();

  @override
  ConsumerState<_StockForm> createState() => _StockFormState();
}

class _StockFormState extends ConsumerState<_StockForm> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _cost = TextEditingController();
  final _nights = TextEditingController();
  late DateTime _bought = dayOf(ref.read(clockProvider)());

  @override
  void dispose() {
    _name.dispose();
    _cost.dispose();
    _nights.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime(_bought.year, _bought.month, _bought.day),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => _bought = dayOf(d));
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    await ref
        .read(stallRepoProvider)
        .addStock(
          name: _name.text,
          bought: _bought,
          costSen: senOf(_cost),
          nights: countOf(_nights),
        );
    if (!mounted) return;
    ref.read(usageProvider).count(UsageEvent.stockAdded);
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text(S.stockSaved)));
  }

  @override
  Widget build(BuildContext context) {
    final cost = parseSen(_cost.text);
    final nights = int.tryParse(_nights.text);
    void refresh(String _) => setState(() {});
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(S.stockTitle, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          TextFormField(
            controller: _name,
            decoration: InputDecoration(
              labelText: S.stockName,
              hintText: S.stockNameHint,
              border: const OutlineInputBorder(),
            ),
            autovalidateMode: recheckAfterError,
            validator: (v) => (v ?? '').trim().isEmpty ? S.stockName : null,
          ),
          const SizedBox(height: 16),
          MoneyField(
            controller: _cost,
            label: S.stockCost,
            required: true,
            positive: true,
            onChanged: refresh,
          ),
          const SizedBox(height: 16),
          CountField(
            controller: _nights,
            label: S.stockNights,
            required: true,
            min: 1,
            onChanged: refresh,
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event),
            title: Text(S.stockBoughtOn),
            subtitle: Text(dayLabel(_bought, year: true)),
            onTap: _pickDate,
          ),
          if (cost != null && nights != null && nights > 0) ...[
            Working(
              S.stockPreview(rm(roundDiv(cost, nights)), rm(cost), nights),
            ),
            const SizedBox(height: 16),
          ],
          MainButton(label: S.save, onPressed: _save),
        ],
      ),
    );
  }
}
