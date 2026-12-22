import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/strings.dart';
import '../../app/usage.dart';
import '../../data/bill_repo.dart';
import '../../data/stall_repo.dart';
import '../../money/dates.dart';
import '../../money/sen.dart';
import '../common/fields.dart';
import 'bill_draft.dart';
import 'bill_editor_screen.dart' show askFriendName;
import 'share_sheet.dart';

/// One shared drink or dish, no receipt: price, who shared, done.
///
/// It keeps its own draft, so a half-done full bill is never touched.
class QuickSplitScreen extends ConsumerStatefulWidget {
  const QuickSplitScreen({super.key});

  @override
  ConsumerState<QuickSplitScreen> createState() => _QuickSplitScreenState();
}

class _QuickSplitScreenState extends ConsumerState<QuickSplitScreen> {
  final _price = TextEditingController();
  final _name = TextEditingController();
  BillDraft _people = BillDraft.fresh('');
  final _ticked = {meId};
  bool _saving = false;

  @override
  void dispose() {
    _price.dispose();
    _name.dispose();
    super.dispose();
  }

  /// The whole thing as a normal bill with one shared item, so saving,
  /// messages and "paid back" work the same as any other bill.
  BillDraft get _bill {
    final name = _name.text.trim().isEmpty ? S.quickItem : _name.text.trim();
    final d = _people
        .copyWith(title: name)
        .addItem(name: name, priceSen: senOf(_price), shared: true);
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
    final bill = _bill;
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
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Form(
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: MoneyField(
                controller: _price,
                label: S.quickPrice,
                positive: true,
                autofocus: true,
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: S.quickName,
                hintText: S.quickItem,
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 20),
            Text(S.whoSharedIt, style: text.titleMedium),
            const SizedBox(height: 8),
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
            if (_people.people.length > 1) ...[
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                key: ValueKey('payer${_people.people.length}'),
                initialValue: _people.payerId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: S.whoPaid,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  for (final p in _people.people)
                    DropdownMenuItem(value: p.id, child: Text(p.shownName)),
                ],
                onChanged: (v) =>
                    setState(() => _people = _people.copyWith(payerId: v)),
              ),
            ],
            const SizedBox(height: 24),
            if (ready) ...[
              Text(S.sharesTitle, style: text.headlineSmall),
              const SizedBox(height: 4),
              Working(equalShareWorking(split.billTotal, split.shares.length)),
              for (final s in split.shares)
                AmountTile(
                  title: bill.person(s.personId).shownName,
                  subtitle: s.isPayer
                      ? S.paidTheBill
                      : S.pays(bill.person(bill.payerId).shownName),
                  amount: rm(s.sen),
                ),
              if (split.billTotal % split.shares.length != 0)
                Working(S.roundingNote),
              const SizedBox(height: 16),
            ],
            MainButton(
              label: S.saveBill,
              onPressed: ready && !_saving ? () => _save(bill) : null,
            ),
            if (!ready) ...[
              const SizedBox(height: 6),
              Center(child: Working(S.quickNeeds)),
            ],
          ],
        ),
      ),
    );
  }
}
