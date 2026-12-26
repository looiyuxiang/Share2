import 'dart:math';

import 'package:flutter/material.dart';

import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../money/sen.dart';
import 'fields.dart';

/// One money question on a full page: the question on top, big number keys
/// and the main button at the bottom. No phone keyboard.
class MoneyPad extends StatefulWidget {
  const MoneyPad({
    super.key,
    this.step,
    required this.title,
    required this.help,
    required this.typed,
    required this.onTyped,
    required this.nextLabel,
    required this.onBack,
    required this.onNext,
    this.warning,
    this.mustFix = false,
    this.optional = false,
    this.extra,
    this.extraMayScroll = false,
  });

  /// "Pack up, 1 of 4"
  final String? step;
  final String title;
  final String help;

  /// What was typed before, like "186.5". The first number pressed replaces
  /// it, so there is nothing to delete first.
  final String typed;
  final ValueChanged<String> onTyped;
  final String Function(int sen) nextLabel;
  final VoidCallback onBack;
  final ValueChanged<int> onNext;

  /// Something to check about the amount, or null. It shows when the main
  /// button is pressed, not while typing. Pressing again goes on, unless
  /// [mustFix].
  final String? Function(int sen)? warning;
  final bool mustFix;

  /// The main button works with nothing typed: RM0.00.
  final bool optional;

  /// One small question that belongs to this one, just above the amount.
  final Widget? extra;

  /// At large text, [extra] scrolls with the question so the number keys stay
  /// on the screen. Only for a question that can be left open.
  final bool extraMayScroll;

  @override
  State<MoneyPad> createState() => _MoneyPadState();
}

class _MoneyPadState extends State<MoneyPad> {
  late String _typed = widget.typed;
  late bool _replace = _typed.isNotEmpty;
  String? _warning;

  void _key(String key) {
    setState(() {
      _typed = typeAmount(_replace && key != deleteKey ? '' : _typed, key);
      _replace = false;
      _warning = null;
    });
    widget.onTyped(_typed);
  }

  void _clear() {
    setState(() {
      _typed = '';
      _warning = null;
    });
    widget.onTyped(_typed);
  }

  void _next(int sen) {
    final warning = widget.warning?.call(sen);
    if (warning != null && (widget.mustFix || _warning == null)) {
      setState(() => _warning = warning);
    } else {
      widget.onNext(sen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colours = Theme.of(context).extension<MoneyColors>()!;
    final sen = parseSen(_typed) ?? 0;
    final shown = 'RM ${_typed.isEmpty ? '0.00' : groupTyped(_typed)}';

    final question = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.step != null)
          Text(
            widget.step!,
            style: text.titleSmall?.copyWith(color: colours.mute),
          ),
        const SizedBox(height: 4),
        Semantics(
          header: true,
          child: Text(widget.title, style: text.headlineSmall),
        ),
        const SizedBox(height: 6),
        // In place of the help, so it fits on a small phone too.
        Semantics(
          liveRegion: _warning != null,
          child: Text(
            _warning ?? widget.help,
            style: text.bodyLarge?.copyWith(
              color: _warning == null ? null : colours.rugi,
              fontWeight: _warning == null ? null : FontWeight.w600,
            ),
          ),
        ),
      ],
    );

    final amount = Semantics(
      liveRegion: true,
      label: rm(sen),
      excludeSemantics: true,
      child: Container(
        height: 84,
        alignment: Alignment.center,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            shown,
            textScaler: TextScaler.noScaling, // already very big
            style: text.displayMedium?.copyWith(
              fontFamily: 'PlusJakartaSans',
              fontWeight: FontWeight.w800,
              color: _typed.isEmpty ? colours.mute : null,
            ),
          ),
        ),
      ),
    );

    final next = Row(
      children: [
        SizedBox(
          width: 72,
          height: 56,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
            onPressed: widget.onBack,
            child: Icon(Icons.arrow_back, semanticLabel: S.back),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: MainButton(
            label: widget.nextLabel(sen),
            icon: Icons.arrow_forward,
            onPressed: widget.optional || _typed.isNotEmpty
                ? () => _next(sen)
                : null,
          ),
        ),
      ],
    );

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) {
            final keys = _Keys(
              height: min(68, max(52, box.maxHeight * 0.1)),
              onKey: _key,
              onClear: _clear,
            );
            final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
            // Too short to pin the keys (a phone on its side): it all scrolls.
            // An extra question needs its own room.
            final extra = widget.extra == null ? 0 : 160 * scale;
            final short = box.maxHeight < 400 + 100 * scale + extra;
            final scrollExtra = short && widget.extraMayScroll;
            if (short && (!scrollExtra || box.maxHeight < 400 + 100 * scale)) {
              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  question,
                  ?widget.extra,
                  amount,
                  keys,
                  const SizedBox(height: 12),
                  next,
                ],
              );
            }
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Column(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: SingleChildScrollView(
                        child: scrollExtra
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  question,
                                  const SizedBox(height: 8),
                                  widget.extra!,
                                ],
                              )
                            : question,
                      ),
                    ),
                  ),
                  if (!scrollExtra) ?widget.extra,
                  amount,
                  keys,
                  const SizedBox(height: 12),
                  next,
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Keys extends StatelessWidget {
  const _Keys({
    required this.height,
    required this.onKey,
    required this.onClear,
  });
  final double height;
  final ValueChanged<String> onKey;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    Widget key(String k) {
      final delete = k == deleteKey;
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: SizedBox(
            height: height,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.zero,
                backgroundColor: scheme.surfaceContainer,
                foregroundColor: scheme.onSurface,
                side: BorderSide(color: scheme.outline),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              onPressed: () => onKey(k),
              onLongPress: delete ? onClear : null,
              child: delete
                  ? Icon(Icons.backspace_outlined, semanticLabel: S.delete)
                  : FittedBox(
                      child: Text(
                        k,
                        semanticsLabel: k == '.' ? S.numberPoint : null,
                        style: text.headlineMedium?.copyWith(
                          fontFamily: 'PlusJakartaSans',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
          ['.', '0', deleteKey],
        ])
          Row(children: [for (final k in row) key(k)]),
      ],
    );
  }
}

/// Asks for one amount on its own page, more than RM0.00 when [positive].
/// Null when the seller goes back.
Future<int?> askMoney(
  BuildContext context, {
  required String title,
  required String help,
  required String typed,
  required String nextLabel,
  bool positive = false,
}) => Navigator.of(context, rootNavigator: true).push<int>(
  MaterialPageRoute(
    builder: (context) => MoneyPad(
      title: title,
      help: help,
      typed: typed,
      onTyped: (_) {},
      nextLabel: (_) => nextLabel,
      warning: (sen) => positive && sen == 0 ? S.moreThanZero : null,
      mustFix: true,
      onBack: () => Navigator.of(context).pop(),
      onNext: (sen) => Navigator.of(context).pop(sen),
    ),
  ),
);
