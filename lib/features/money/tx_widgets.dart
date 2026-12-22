import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../data/money_repo.dart';
import '../../data/stall_repo.dart';
import '../../money/categories.dart';
import '../../money/dates.dart';
import '../../money/sen.dart';
import '../common/fields.dart';

IconData categoryIcon(Category c) => switch (c) {
  Category.income => Icons.payments_outlined,
  Category.topUp => Icons.swap_horiz,
  Category.food => Icons.restaurant,
  Category.groceries => Icons.shopping_basket_outlined,
  Category.transport => Icons.directions_car_outlined,
  Category.shopping => Icons.shopping_bag_outlined,
  Category.bills => Icons.receipt_long_outlined,
  Category.rent => Icons.home_outlined,
  Category.fun => Icons.movie_outlined,
  Category.transfers => Icons.send_outlined,
  Category.others => Icons.more_horiz,
};

final _shortDay = DateFormat('d MMM');
String shortDay(DateTime d) =>
    _shortDay.format(DateTime(d.year, d.month, d.day));

/// "+RM12.00" or "−RM12.00".
String signedAmount(int sen, Direction dir) =>
    '${dir == Direction.moneyIn ? '+' : '−'}${rm(sen)}';

/// One transaction. Rows left out of totals are faded and say so.
class TxTile extends StatelessWidget {
  const TxTile({super.key, required this.saved, this.onTap});
  final SavedTx saved;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = saved.tx;
    final colours = Theme.of(context).extension<MoneyColors>()!;
    final sub = [
      shortDay(t.date),
      t.category.label,
      if (saved.bank.isNotEmpty) saved.bank,
      if (t.leftOut) S.leftOut,
      if (t.stall) S.stallLabel,
    ].join(' · ');
    return AmountTile(
      faded: !t.counts && t.category != Category.topUp,
      leading: CircleAvatar(
        backgroundColor: AppColors.gold.withValues(alpha: 0.18),
        child: Icon(categoryIcon(t.category), color: AppColors.purple),
      ),
      title: t.description,
      subtitle: sub,
      amount: signedAmount(t.sen, t.dir),
      amountColour: t.isIn ? colours.untung : null,
      onTap: onTap,
    );
  }
}

/// Change a transaction's category, leave it out of totals, or delete it.
Future<void> showTxSheet(BuildContext context, SavedTx saved) =>
    showFormSheet(context, (ctx) => _TxSheet(saved: saved));

class _TxSheet extends ConsumerStatefulWidget {
  const _TxSheet({required this.saved});
  final SavedTx saved;

  @override
  ConsumerState<_TxSheet> createState() => _TxSheetState();
}

class _TxSheetState extends ConsumerState<_TxSheet> {
  late Category _category = widget.saved.tx.category;
  late bool _leftOut = widget.saved.tx.leftOut;

  @override
  Widget build(BuildContext context) {
    final t = widget.saved.tx;
    final text = Theme.of(context).textTheme;
    final repo = ref.read(moneyRepoProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(t.description, style: text.titleLarge),
        const SizedBox(height: 4),
        Text(
          [
            dayLabel(t.date, year: true),
            if (widget.saved.bank.isNotEmpty) widget.saved.bank,
            signedAmount(t.sen, t.dir),
          ].join(' · '),
          style: text.bodyLarge,
        ),
        const SizedBox(height: 16),
        CategoryPicker(
          value: _category,
          onChanged: (c) => setState(() => _category = c),
        ),
        const SizedBox(height: 8),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          value: _leftOut,
          onChanged: (v) => setState(() => _leftOut = v ?? false),
          title: const Text(S.leaveOut),
          subtitle: const Text(S.leaveOutHint),
        ),
        const SizedBox(height: 12),
        MainButton(
          label: S.save,
          onPressed: () async {
            await repo.change(
              widget.saved.id,
              category: _category,
              leftOut: _leftOut,
            );
            if (context.mounted) Navigator.of(context).pop();
          },
        ),
        const SizedBox(height: 8),
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).extension<MoneyColors>()!.rugi,
          ),
          onPressed: () async {
            final yes = await showDialog<bool>(
              context: context,
              builder: (c) => AlertDialog(
                content: const Text(S.deleteTxAsk),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(c, false),
                    child: const Text(S.cancel),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(c, true),
                    child: const Text(S.delete),
                  ),
                ],
              ),
            );
            if (yes != true) return;
            await repo.delete(widget.saved.id);
            if (context.mounted) Navigator.of(context).pop();
          },
          child: const Text(S.deleteTx),
        ),
      ],
    );
  }
}

class CategoryPicker extends StatelessWidget {
  const CategoryPicker({
    super.key,
    required this.value,
    required this.onChanged,
  });
  final Category value;
  final ValueChanged<Category> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<Category>(
    initialValue: value,
    isExpanded: true,
    decoration: const InputDecoration(
      labelText: S.category,
      border: OutlineInputBorder(),
    ),
    items: [
      for (final c in Category.values)
        DropdownMenuItem(value: c, child: Text(c.label)),
    ],
    onChanged: (c) {
      if (c != null) onChanged(c);
    },
  );
}

/// Add one transaction by hand: amount, what for, in or out, date.
/// The category is guessed from the words until you pick one.
Future<void> showAddTxSheet(BuildContext context) =>
    showFormSheet(context, (ctx) => const _AddTxSheet());

class _AddTxSheet extends ConsumerStatefulWidget {
  const _AddTxSheet();

  @override
  ConsumerState<_AddTxSheet> createState() => _AddTxSheetState();
}

class _AddTxSheetState extends ConsumerState<_AddTxSheet> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _desc = TextEditingController();
  Direction _dir = Direction.moneyOut;
  late DateTime _date = dayOf(ref.read(clockProvider)());
  Category? _picked;

  Category get _category => _picked ?? categorize(_desc.text.trim(), _dir);

  @override
  void dispose() {
    _amount.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final now = ref.read(clockProvider)();
    await ref
        .read(moneyRepoProvider)
        .add(
          [
            NewTx(
              date: _date,
              description: _desc.text.trim(),
              sen: senOf(_amount),
              dir: _dir,
              category: _category,
            ),
          ],
          source: TxSource.hand,
          now: now,
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(S.addByHand, style: text.titleLarge),
          const SizedBox(height: 16),
          ChoiceWrap<Direction>(
            options: const [
              (Direction.moneyOut, S.moneyOut),
              (Direction.moneyIn, S.moneyIn),
            ],
            selected: _dir,
            onSelected: (d) => setState(() => _dir = d),
          ),
          const SizedBox(height: 16),
          MoneyField(
            controller: _amount,
            label: S.amount,
            required: true,
            positive: true,
            autofocus: true,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _desc,
            textCapitalization: TextCapitalization.sentences,
            inputFormatters: [LengthLimitingTextInputFormatter(80)],
            decoration: const InputDecoration(
              labelText: S.whatFor,
              hintText: S.whatForHint,
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
            autovalidateMode: recheckAfterError,
            validator: (v) =>
                v == null || v.trim().isEmpty ? S.enterWhatFor : null,
          ),
          const SizedBox(height: 12),
          CategoryPicker(
            key: ValueKey(_category),
            value: _category,
            onChanged: (c) => setState(() => _picked = c),
          ),
          const SizedBox(height: 4),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event),
            title: const Text(S.date),
            subtitle: Text(dayLabel(_date, year: true)),
            onTap: () async {
              final today = dayOf(ref.read(clockProvider)());
              final d = await showDatePicker(
                context: context,
                initialDate: DateTime(_date.year, _date.month, _date.day),
                firstDate: DateTime(today.year - 5),
                lastDate: DateTime(today.year, today.month, today.day),
              );
              if (d != null) {
                setState(() => _date = day(d.year, d.month, d.day));
              }
            },
          ),
          const SizedBox(height: 12),
          MainButton(label: S.save, onPressed: _save),
        ],
      ),
    );
  }
}
