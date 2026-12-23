import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/saved_text.dart';
import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../data/money_repo.dart';
import '../../data/stall_repo.dart';
import '../../money/categories.dart';
import '../../money/dates.dart';
import '../../money/sen.dart';
import '../../money/spending.dart';
import '../common/fields.dart';
import '../common/money_pad.dart';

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
      if (t.description.isNotEmpty) t.category.label,
      if (saved.bank.isNotEmpty) bankName(saved.bank),
      if (t.leftOut) S.leftOut,
      if (t.stall) S.stallLabel,
    ].join(' · ');
    return AmountTile(
      faded: !t.counts && t.category != Category.topUp,
      leading: CircleAvatar(
        backgroundColor: AppColors.gold.withValues(alpha: 0.18),
        child: Icon(
          categoryIcon(t.category),
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
      title: txName(t),
      subtitle: sub,
      amount: signedAmount(t.sen, t.dir),
      amountColour: t.isIn ? colours.untung : null,
      onTap: onTap,
    );
  }
}

/// What a row is called: its words, or its category when none were typed.
String txName(Tx t) =>
    t.description.isEmpty ? t.category.label : savedText(t.description);

/// Fix one transaction: its category, whether it counts, or delete it. One
/// you typed by hand can be changed all over; a statement row stays as the
/// bank printed it.
Future<void> showTxSheet(BuildContext context, SavedTx saved) =>
    showFormSheet(context, (ctx) => _TxSheet(saved: saved));

class _TxSheet extends ConsumerStatefulWidget {
  const _TxSheet({required this.saved});
  final SavedTx saved;

  @override
  ConsumerState<_TxSheet> createState() => _TxSheetState();
}

class _TxSheetState extends ConsumerState<_TxSheet> {
  late final Tx _was = widget.saved.tx;
  late Category _category = _was.category;
  late bool _leftOut = _was.leftOut;
  late int _sen = _was.sen;
  late DateTime _date = _was.date;
  late String _note = _was.description;

  Future<void> _askAmount() async {
    final sen = await askMoney(
      context,
      title: S.spendAsk,
      help: S.spendAskHelp,
      typed: senText(_sen),
      nextLabel: S.next,
      positive: true,
    );
    if (sen != null && mounted) setState(() => _sen = sen);
  }

  Future<void> _askNote() async {
    final note = await askText(
      context,
      title: S.note,
      label: S.note,
      initial: _note,
      hint: S.whatForHint,
    );
    if (note != null && mounted) setState(() => _note = note.trim());
  }

  Future<void> _askDay() async {
    final d = await askDay(
      context,
      now: _date,
      today: dayOf(ref.read(clockProvider)()),
    );
    if (d != null && mounted) setState(() => _date = d);
  }

  Future<void> _save({required bool byHand}) async {
    await ref
        .read(moneyRepoProvider)
        .change(
          widget.saved.id,
          category: _category,
          leftOut: _leftOut,
          sen: byHand ? _sen : null,
          description: byHand ? _note : null,
          date: byHand ? _date : null,
        );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    if (!await askDelete(context, S.deleteTxAsk)) return;
    await ref.read(moneyRepoProvider).delete(widget.saved.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final byHand = widget.saved.source == TxSource.hand;
    final categories = categoriesFor(_was.dir, topUp: !byHand);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (byHand)
          Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ChangeRow(
                  icon: Icons.payments_outlined,
                  title: signedAmount(_sen, _was.dir),
                  note: S.amount,
                  onTap: _askAmount,
                ),
                const Divider(height: 1),
                ChangeRow(
                  icon: Icons.event,
                  title: dayLabel(_date, year: true),
                  note: S.date,
                  onTap: _askDay,
                ),
                const Divider(height: 1),
                ChangeRow(
                  icon: Icons.edit_outlined,
                  title: _note.isEmpty ? S.addNote : _note,
                  note: S.note,
                  onTap: _askNote,
                ),
              ],
            ),
          )
        else ...[
          Text(txName(_was), style: text.titleLarge),
          const SizedBox(height: 4),
          Text(
            [
              dayLabel(_was.date, year: true),
              if (widget.saved.bank.isNotEmpty) bankName(widget.saved.bank),
              signedAmount(_was.sen, _was.dir),
            ].join(' · '),
            style: text.bodyLarge,
          ),
        ],
        const SizedBox(height: 16),
        Text(S.category, style: text.titleMedium),
        const SizedBox(height: 8),
        ChoiceWrap<Category>(
          options: [
            for (final c in Category.values)
              if (categories.contains(c) || c == _was.category) (c, c.label),
          ],
          selected: _category,
          onSelected: (c) => setState(() => _category = c),
        ),
        const SizedBox(height: 8),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          value: _leftOut,
          onChanged: (v) => setState(() => _leftOut = v ?? false),
          title: Text(S.leaveOut),
          subtitle: Text(S.leaveOutHint),
        ),
        const SizedBox(height: 12),
        MainButton(
          label: S.save,
          onPressed: () => _save(byHand: byHand),
        ),
        const SizedBox(height: 8),
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).extension<MoneyColors>()!.rugi,
          ),
          onPressed: _delete,
          child: Text(S.deleteTx),
        ),
      ],
    );
  }
}
