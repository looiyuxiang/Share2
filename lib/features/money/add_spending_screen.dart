import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/strings.dart';
import '../../app/usage.dart';
import '../../data/money_repo.dart';
import '../../data/stall_repo.dart';
import '../../money/categories.dart';
import '../../money/dates.dart';
import '../../money/sen.dart';
import '../common/bottom_action.dart';
import '../common/fields.dart';
import '../common/money_pad.dart';
import '../common/step_slide.dart';
import '../common/tiles.dart';
import '../stall/stall_book.dart';
import 'tx_widgets.dart';

/// Add spending: how much, then one tap on what it was for. That tap saves
/// it. A note, another day and money in are extra.
class AddSpendingScreen extends ConsumerStatefulWidget {
  const AddSpendingScreen({super.key});

  @override
  ConsumerState<AddSpendingScreen> createState() => _AddSpendingScreenState();
}

class _AddSpendingScreenState extends ConsumerState<AddSpendingScreen> {
  static const _amount = 0, _what = 1;

  int _step = _amount;
  String _typed = '';
  String _note = '';
  bool _moneyIn = false;
  bool _busy = false;
  late DateTime _date = _today;

  DateTime get _today => dayOf(ref.read(clockProvider)());
  int get _sen => parseSen(_typed) ?? 0;

  Future<void> _save(Category category) async {
    if (_busy) return;
    _busy = true;
    final messenger = ScaffoldMessenger.of(context);
    final repo = ref.read(moneyRepoProvider);
    try {
      final ids = await repo.add(
        [
          NewTx(
            date: _date,
            description: _note.trim(),
            sen: _sen,
            dir: _moneyIn ? Direction.moneyIn : Direction.moneyOut,
            category: category,
          ),
        ],
        source: TxSource.hand,
        now: ref.read(clockProvider)(),
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(
          persist: false,
          content: Text(S.savedAs(category.label, rm(_sen))),
          action: SnackBarAction(
            label: S.undo,
            onPressed: () => repo.delete(ids.single),
          ),
        ),
      );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(S.somethingWrong)));
    } finally {
      _busy = false;
    }
  }

  /// Stock that lasts one night: the first selling night from that day pays
  /// for it. It is the stall's cost, so it is not in Money as well.
  Future<void> _saveForStall() async {
    if (_busy) return;
    _busy = true;
    final messenger = ScaffoldMessenger.of(context);
    final repo = ref.read(stallRepoProvider);
    try {
      final id = await repo.addStock(
        name: _note,
        bought: _date,
        costSen: _sen,
        nights: 1,
      );
      if (!mounted) return;
      ref.read(usageProvider).count(UsageEvent.stockAdded);
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(
          persist: false,
          duration: const Duration(seconds: 8),
          content: Text(S.stallCostSaved(rm(_sen), dayLabel(_date))),
          action: SnackBarAction(
            label: S.undo,
            onPressed: () => repo.deleteStock(id),
          ),
        ),
      );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(S.somethingWrong)));
    } finally {
      _busy = false;
    }
  }

  Future<void> _askNote() async {
    final note = await askText(
      context,
      title: S.addNote,
      label: S.note,
      initial: _note,
      hint: S.whatForHint,
    );
    if (note != null && mounted) setState(() => _note = note.trim());
  }

  Future<void> _askDay() async {
    final d = await askDay(context, now: _date, today: _today);
    if (d != null && mounted) setState(() => _date = d);
  }

  Widget _whatPage() {
    final text = Theme.of(context).textTheme;
    final hasStall =
        ref.watch(stallBookProvider).value?.snap.profile.stallSetUp ?? false;
    return Scaffold(
      body: BottomActionPage(
        fromBottom: true,
        action: OutlinedButton(
          style: bigOutlined(context),
          onPressed: () => setState(() => _step = _amount),
          child: Text(S.back),
        ),
        groups: [
          [
            const SizedBox(height: 8),
            Semantics(
              header: true,
              child: Text(
                _moneyIn ? S.incomeWhat(rm(_sen)) : S.spendWhat(rm(_sen)),
                style: text.headlineSmall,
              ),
            ),
            const SizedBox(height: 6),
            Text(S.oneTapSaves(dayLabel(_date)), style: text.bodyLarge),
            const SizedBox(height: 16),
          ],
          [
            Wrap(
              spacing: 8,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.event),
                  label: Text(dayLabel(_date)),
                  onPressed: _askDay,
                ),
                ActionChip(
                  avatar: const Icon(Icons.edit_outlined),
                  label: Text(_note.isEmpty ? S.addNote : _note),
                  onPressed: _askNote,
                ),
                FilterChip(
                  label: Text(S.isMoneyIn),
                  selected: _moneyIn,
                  onSelected: (v) => setState(() => _moneyIn = v),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (!_moneyIn && hasStall)
              TileGrid(
                oneInARow: true,
                tiles: [
                  BigTile(
                    icon: Icons.storefront_outlined,
                    label: S.forMyStall,
                    note: S.forMyStallHelp,
                    onTap: _saveForStall,
                  ),
                ],
              ),
            TileGrid(
              tiles: [
                for (final c in categoriesFor(
                  _moneyIn ? Direction.moneyIn : Direction.moneyOut,
                ))
                  BigTile(
                    icon: categoryIcon(c),
                    label: c.label,
                    onTap: () => _save(c),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _step == _amount,
    onPopInvokedWithResult: (popped, _) {
      if (!popped) setState(() => _step = _amount);
    },
    child: StepSlide(
      step: _step,
      child: _step == _what
          ? _whatPage()
          : MoneyPad(
              title: S.spendAsk,
              help: S.spendAskHelp,
              typed: _typed,
              onTyped: (t) => _typed = t,
              nextLabel: (_) => S.next,
              warning: (sen) => sen == 0 ? S.moreThanZero : null,
              mustFix: true,
              onBack: () => Navigator.of(context).pop(),
              onNext: (_) => setState(() => _step = _what),
            ),
    ),
  );
}
