import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/strings.dart';
import '../../app/usage.dart';
import '../../data/database.dart';
import '../../data/stall_repo.dart';
import '../../money/dates.dart';
import '../../money/sen.dart';
import '../../money/stall.dart';
import '../../money/tng_fee.dart';
import '../common/bottom_action.dart';
import '../common/fields.dart';
import '../common/money_pad.dart';
import 'night_lines.dart';
import 'stall_book.dart';
import 'stall_sheets.dart';
import 'tng_choice.dart';

/// Opens pack up. With two or more stalls open it asks which one first.
Future<void> openPackUp(BuildContext context, StallBook book) async {
  final open = book.openStalls;
  if (open.isEmpty) return;
  final id = open.length == 1
      ? open.single.id
      : await showFormSheet<int>(
          context,
          (ctx) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(S.whichStall, style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 8),
              for (final s in open)
                ListTile(
                  minTileHeight: 64,
                  leading: const Icon(Icons.storefront_outlined),
                  title: Text(book.stallName(s)),
                  subtitle: Text(timeLabel(s.startedAt)),
                  onTap: () => Navigator.pop(ctx, s.id),
                ),
            ],
          ),
        );
  if (id != null && context.mounted) await context.push('/packup/$id');
}

/// Pack up: four money questions, one on each page, then the result.
class PackUpScreen extends ConsumerWidget {
  const PackUpScreen({super.key, required this.stallId});
  final int stallId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookAsync = ref.watch(stallBookProvider);
    final book = bookAsync.value;
    final stall = book?.stall(stallId);
    if (stall == null) {
      return Scaffold(
        appBar: AppBar(title: Text(S.packUp)),
        body:
            loadProblem(bookAsync) ??
            Center(
              child: book == null
                  ? const CircularProgressIndicator()
                  : Text(S.nothingThisNight),
            ),
      );
    }
    return _PackUp(book: book!, stall: stall);
  }
}

class _PackUp extends ConsumerStatefulWidget {
  const _PackUp({required this.book, required this.stall});
  final StallBook book;
  final Stall stall;

  @override
  ConsumerState<_PackUp> createState() => _PackUpState();
}

class _PackUpState extends ConsumerState<_PackUp>
    with SingleTickerProviderStateMixin {
  static const _cash = 0, _qr = 1, _paid = 2, _goods = 3, _result = 4;

  /// Each new question slides in. Until it has, taps do nothing, so a double
  /// tap on Next can't answer the next question too.
  late final _slide = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
    value: 1,
  );
  late final DateTime _night = parseNightKey(widget.stall.night);
  late final int _qrBefore = widget.book.qrIn(_night).sen;
  late final bool _hadTotal = widget.book.qrIn(_night).usesTotal;

  int _step = _cash;

  /// Another stall on the same night, open or packed up.
  bool get _manyStalls =>
      widget.book.snap.stalls
          .where((s) => s.night == widget.stall.night)
          .length >
      1;
  bool _busy = false;
  late final _typed = [
    _textOf(widget.stall.floatEndSen),
    _textOf(_qrBefore == 0 ? null : _qrBefore),
    _textOf(
      widget.stall.cashForSuppliesSen == 0
          ? null
          : widget.stall.cashForSuppliesSen,
    ),
    _textOf(widget.stall.goodsCostSen == 0 ? null : widget.stall.goodsCostSen),
  ];
  late bool _feeFromBox = widget.book.feeFromBoxGuess(widget.stall);
  late TngAnswer? _tng = widget.book.tngGuess(_night);

  static String _textOf(int? sen) => sen == null ? '' : senText(sen);

  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

  void _go(int step) {
    setState(() => _step = step);
    _slide.forward(from: 0);
  }

  /// Back goes one question back. From the first question it leaves, but
  /// asks first when the stall is not packed up yet: nothing is saved, and
  /// the stall stays open.
  Future<void> _back() async {
    if (_step == _result) return Navigator.of(context).pop();
    if (_step != _cash) return _go(_step - 1);
    if (widget.stall.floatEndSen == null) {
      final leave = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          content: Text(S.leavePackUpAsk),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(S.leave),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(S.keepPackingUp),
            ),
          ],
        ),
      );
      if (leave != true) return;
    }
    if (mounted) Navigator.of(context).pop();
  }

  int _sen(int step) => parseSen(_typed[step]) ?? 0;

  /// The cash side of tonight from the answers so far.
  StallEntry get _entry => StallEntry(
    floatStart: widget.stall.floatStartSen,
    floatEnd: _sen(_cash),
    cashForSupplies: _sen(_paid),
    cashTaken: widget.stall.cashTakenSen,
    fee: widget.stall.feeSen,
    feeFromBox: _feeFromBox && widget.stall.feeSen > 0,
  );

  /// Cash sales below zero can't be right: says so with the working and
  /// goes back to the box count. True when the cash adds up.
  Future<bool> _cashAddsUp() async {
    final entry = _entry;
    if (entry.cashSales >= 0) return true;
    final change = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(S.cashBelowZeroTitle),
        content: Text(S.cashBelowZero(entry.cashWorking)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(S.changeStart),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(S.checkAgain),
          ),
        ],
      ),
    );
    if (!mounted) return false;
    if (change == true) await _changeStart();
    if (mounted) _go(_cash);
    return false;
  }

  Future<void> _changeStart() async {
    final sen = await askMoney(
      context,
      title: S.floatStart,
      help: S.floatStartHelp,
      typed: senText(widget.stall.floatStartSen),
      nextLabel: S.save,
    );
    if (sen == null || !mounted) return;
    await ref
        .read(stallRepoProvider)
        .updateStall(widget.stall.copyWith(floatStartSen: sen));
  }

  /// Saved before the result shows: many sellers read it and put the phone
  /// away.
  Future<void> _save() async {
    if (_busy) return;
    if (!await _cashAddsUp()) return;
    _busy = true;
    // Fix comes back here with the stall already packed up.
    final first = widget.stall.floatEndSen == null;
    try {
      int sen(int step) => _sen(step);
      await ref
          .read(stallRepoProvider)
          .packUp(
            stallId: widget.stall.id,
            floatEndSen: sen(_cash),
            qrTotalSen: sen(_qr),
            cashForSuppliesSen: sen(_paid),
            feeFromBox: _feeFromBox && widget.stall.feeSen > 0,
            goodsCostSen: sen(_goods),
            tng: _tng,
            now: ref.read(clockProvider)(),
          );
      if (!mounted) return;
      // The sample stall is only for looking around.
      if (first && !widget.stall.sample) {
        ref.read(usageProvider).count(UsageEvent.nightPackedUp);
      }
      _go(_result);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(S.somethingWrong)));
      }
    } finally {
      _busy = false;
    }
  }

  Widget _pad({
    required String title,
    required String help,
    required String Function(int sen) nextLabel,
    required VoidCallback onNext,
    String? Function(int sen)? warning,
    bool mustFix = false,
    bool optional = true,
    Widget? extra,
    bool extraMayScroll = false,
  }) => MoneyPad(
    key: ValueKey(_step),
    step: S.packUpStep(_step + 1),
    title: title,
    help: help,
    typed: _typed[_step],
    onTyped: (t) => _typed[_step] = t,
    nextLabel: nextLabel,
    warning: warning,
    mustFix: mustFix,
    optional: optional,
    extra: extra,
    extraMayScroll: extraMayScroll,
    onBack: () => _back(),
    onNext: (_) => onNext(),
  );

  @override
  Widget build(BuildContext context) {
    final start = widget.stall.floatStartSen;
    final fee = widget.stall.feeSen;
    final had = widget.book.qrIn(_night);
    final page = switch (_step) {
      _cash => _pad(
        title: S.floatEnd,
        help: S.cashAskHelp(rm(start)),
        nextLabel: (_) => S.next,
        warning: (sen) => sen < start ? S.cashLow(rm(start)) : null,
        optional: false,
        onNext: () => _go(_qr),
      ),
      _qr => _pad(
        // With two stalls tonight the QR total is for both: they share one
        // e-wallet, so it is split between them by cash sales.
        title: _manyStalls ? S.qrAskAll : S.qrAsk,
        help: _hadTotal
            ? S.qrAskAgain(rm(_qrBefore))
            : had.count > 0
            ? S.qrAskHave(had.count, rm(had.payments))
            : _manyStalls
            ? S.qrAskAllHelp
            : S.qrAskHelp,
        nextLabel: (sen) => sen == 0 ? S.noQrTonight : S.next,
        // The payments already added are real money, so they are the least.
        warning: (sen) => sen < had.payments
            ? S.qrTooLow(rm(had.payments))
            : tngTooMuch(_tng, sen),
        mustFix: true,
        extra: TngChoice(
          value: _tng,
          onChanged: (a) => setState(() => _tng = a),
        ),
        extraMayScroll: true,
        onNext: () => _go(_paid),
      ),
      _paid => _pad(
        title: S.paidAsk,
        help: fee == 0 ? S.paidAskHelp : S.paidAskHelpFee,
        nextLabel: (sen) => sen == 0 ? S.nothingPaid : S.next,
        extra: fee == 0
            ? null
            : _FeeTick(
                fee: fee,
                value: _feeFromBox,
                onChanged: (v) => setState(() => _feeFromBox = v),
              ),
        onNext: () async {
          if (await _cashAddsUp()) _go(_goods);
        },
      ),
      _goods => _pad(
        title: S.goodsAsk,
        help: [
          S.goodsAskHelp,
          if (widget.book.stockOn(_night) case final stock when stock > 0)
            S.goodsStock(rm(stock)),
          if (widget.book.lastGoodsCost(widget.stall) case final last?)
            S.goodsLast(rm(last)),
        ].join('\n'),
        nextLabel: (sen) => sen == 0 ? S.noGoods : S.seeResult,
        onNext: _save,
      ),
      _ => _Result(
        book: widget.book,
        stall: widget.stall,
        onFix: () => _go(_cash),
      ),
    };
    return PopScope(
      canPop: _step == _result,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _back();
      },
      child: AnimatedBuilder(
        animation: _slide,
        builder: (context, child) => IgnorePointer(
          ignoring: _slide.value < 1,
          child: FractionalTranslation(
            translation: Offset(
              0.15 * (1 - Curves.easeOut.transform(_slide.value)),
              0,
            ),
            child: child,
          ),
        ),
        child: page,
      ),
    );
  }
}

/// "Stall fee RM15.00 was paid from the box". That cash is missing from the
/// count, so without this the fee would be taken off twice.
class _FeeTick extends StatelessWidget {
  const _FeeTick({
    required this.fee,
    required this.value,
    required this.onChanged,
  });
  final int fee;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(top: 8),
    clipBehavior: Clip.antiAlias,
    child: CheckboxListTile(
      value: value,
      onChanged: (v) => onChanged(v ?? false),
      controlAffinity: ListTileControlAffinity.leading,
      title: Text(S.feeFromBox(rm(fee))),
    ),
  );
}

/// The night's profit or loss with its full working. Already saved.
class _Result extends StatelessWidget {
  const _Result({required this.book, required this.stall, required this.onFix});
  final StallBook book;
  final Stall stall;
  final VoidCallback onFix;

  @override
  Widget build(BuildContext context) {
    final date = parseNightKey(stall.night);
    final n = book.night(date);
    if (n == null || stall.floatEndSen == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final qrWorking = book.qrIn(date).working;
    return Scaffold(
      body: BottomActionPage(
        action: SideAndMain(
          side: OutlinedButton(
            style: bigOutlined(context),
            onPressed: onFix,
            child: Text(S.fix, textAlign: TextAlign.center),
          ),
          main: MainButton(
            label: S.done,
            onPressed: () => context.go('/stall'),
          ),
        ),
        groups: [
          [
            NightHero(night: n),
            const SizedBox(height: 12),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: NightLines(night: n),
              ),
            ),
            const SizedBox(height: 12),
            Working(StallBook.entryOf(stall).cashWorking),
            if (qrWorking != null) ...[
              const SizedBox(height: 8),
              Working(qrWorking),
            ],
            const SizedBox(height: 8),
            Working(S.nightSaved),
            const SizedBox(height: 8),
          ],
          [
            TextButton(
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: () => showStallSheet(context, stall, counted: false),
              child: Text(S.addDetails, textAlign: TextAlign.center),
            ),
          ],
        ],
      ),
    );
  }
}
