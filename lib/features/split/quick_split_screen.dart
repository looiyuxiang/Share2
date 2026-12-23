import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/strings.dart';
import '../../app/usage.dart';
import '../../data/bill_repo.dart';
import '../../data/stall_repo.dart';
import '../../money/dates.dart';
import '../../money/sen.dart';
import '../common/bottom_action.dart';
import '../common/fields.dart';
import '../common/money_pad.dart';
import '../common/step_slide.dart';
import 'bill_draft.dart';
import 'bill_editor_screen.dart' show ShareCard;
import 'bill_people.dart';
import 'share_sheet.dart';

/// One shared drink or dish, no receipt: the price, who shared, done.
///
/// It keeps its own draft, so a half-done full bill is never touched.
class QuickSplitScreen extends ConsumerStatefulWidget {
  const QuickSplitScreen({super.key});

  @override
  ConsumerState<QuickSplitScreen> createState() => _QuickSplitScreenState();
}

class _QuickSplitScreenState extends ConsumerState<QuickSplitScreen> {
  String _typed = '';

  /// The price, once Next is pressed. Null: still asking.
  int? _priceSen;
  String _name = '';
  BillDraft _people = BillDraft.fresh('');
  final _ticked = {meId};
  bool _saving = false;

  /// The whole thing as a normal bill with one shared item, so saving,
  /// messages and "paid back" work the same as any other bill.
  BillDraft _bill(int priceSen) {
    final name = _name.trim().isEmpty ? S.quickItem : _name.trim();
    final d = _people
        .copyWith(title: name)
        .addItem(name: name, priceSen: priceSen);
    return d.shareItem(d.items.single.id, _ticked);
  }

  void _add(String name) => setState(() {
    _people = _people.addPerson(name);
    _ticked.add(_people.people.last.id);
  });

  Future<void> _addFriend() async {
    final name = await askFriendName(context, ref, _people);
    if (name != null && mounted) _add(name);
  }

  Future<void> _addName() async {
    final name = await askText(
      context,
      title: S.quickName,
      label: S.note,
      initial: _name,
      hint: S.quickItem,
    );
    if (name != null && mounted) setState(() => _name = name);
  }

  Future<void> _save(BillDraft bill) async {
    setState(() => _saving = true);
    final now = ref.read(clockProvider)();
    final messenger = ScaffoldMessenger.of(context);
    final id = await ref
        .read(billRepoProvider)
        .save(bill, date: dayOf(now), now: now);
    if (!mounted) return;
    ref.read(usageProvider).count(UsageEvent.billSaved);
    messenger.showSnackBar(SnackBar(content: Text(S.billSaved)));
    context.pushReplacement('/split/bill/$id');
  }

  @override
  Widget build(BuildContext context) {
    final price = _priceSen;
    return PopScope(
      canPop: price == null,
      onPopInvokedWithResult: (left, _) {
        if (!left) setState(() => _priceSen = null);
      },
      child: StepSlide(
        step: price == null ? 0 : 1,
        child: price == null
            ? MoneyPad(
                title: S.spendAsk,
                help: S.quickAskHelp,
                typed: _typed,
                onTyped: (v) => _typed = v,
                nextLabel: (_) => S.next,
                warning: (sen) => sen == 0 ? S.moreThanZero : null,
                mustFix: true,
                onBack: () => context.pop(),
                onNext: (sen) => setState(() => _priceSen = sen),
              )
            : _who(context, price),
      ),
    );
  }

  Widget _who(BuildContext context, int price) {
    final bill = _bill(price);
    final split = bill.split;
    final text = Theme.of(context).textTheme;
    final onBill = _people.people.map((p) => p.name.toLowerCase()).toSet();
    final known = ref
        .watch(knownFriendsProvider)
        .where((n) => !onBill.contains(n.toLowerCase()))
        .take(8)
        .toList();
    // Someone other than the payer has to owe something.
    final ready = bill.canSave && split.shares.any((s) => !s.isPayer);

    return Scaffold(
      appBar: AppBar(title: Text(S.quickSplit)),
      body: PinnedAction(
        action: SideAndMain(
          side: OutlinedButton(
            style: bigOutlined(context),
            onPressed: () => setState(() => _priceSen = null),
            child: Text(S.back),
          ),
          main: MainButton(
            label: S.saveBill,
            onPressed: ready && !_saving ? () => _save(bill) : null,
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          children: [
            Semantics(
              header: true,
              child: Text(S.whoSharedIt, style: text.headlineSmall),
            ),
            const SizedBox(height: 4),
            Working(
              ready
                  ? equalShareWorking(split.billTotal, split.shares.length)
                  : '${rm(price)} · ${S.quickNeeds}',
            ),
            const SizedBox(height: 12),
            SharerChips(
              draft: _people,
              ticked: _ticked,
              onToggle: (id) => setState(
                () =>
                    _ticked.contains(id) ? _ticked.remove(id) : _ticked.add(id),
              ),
              suggestions: known,
              onSuggestion: _add,
              onAddFriend: _addFriend,
            ),
            const SizedBox(height: 16),
            if (_people.people.length > 1) ...[
              PayerChoice(
                draft: _people,
                onPicked: (id) =>
                    setState(() => _people = _people.copyWith(payerId: id)),
              ),
              const SizedBox(height: 16),
            ],
            if (ready) ...[
              for (final s in split.payerLast) ShareCard(draft: bill, share: s),
              if (split.billTotal % split.shares.length != 0)
                Working(S.roundingNote),
            ],
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: _addName,
                icon: const Icon(Icons.edit_outlined),
                label: Text(_name.trim().isEmpty ? S.quickName : _name.trim()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
