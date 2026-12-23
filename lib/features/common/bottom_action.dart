import 'dart:math';

import 'package:flutter/material.dart';

/// A page whose main button is always at the bottom, where the thumb is.
/// The [groups] are spread over the page, the last one just above the button.
/// When they don't fit, they scroll.
class BottomActionPage extends StatelessWidget {
  const BottomActionPage({
    super.key,
    required this.groups,
    required this.action,
    this.fromBottom = false,
  });
  final List<List<Widget>> groups;
  final Widget action;

  /// When it doesn't fit, show the last group first instead of the top.
  final bool fromBottom;

  static const _padding = EdgeInsets.fromLTRB(20, 12, 20, 8);

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              padding: _padding,
              reverse: fromBottom,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: max(0, box.maxHeight - _padding.vertical),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final g in groups)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: g,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: action,
        ),
      ],
    ),
  );
}

/// A small choice on the left and the main button on the right. From 120% text
/// they stack, the main button lowest: "Betulkan" no longer fits beside it.
class SideAndMain extends StatelessWidget {
  const SideAndMain({super.key, required this.side, required this.main});
  final Widget side;
  final Widget main;

  @override
  Widget build(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(16) > 19
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [side, const SizedBox(height: 8), main],
        )
      : Row(
          children: [
            Expanded(flex: 2, child: side),
            const SizedBox(width: 10),
            Expanded(flex: 3, child: main),
          ],
        );
}

/// The style of a big second choice next to, or in place of, the gold button.
ButtonStyle bigOutlined(BuildContext context) => OutlinedButton.styleFrom(
  minimumSize: const Size.fromHeight(56),
  foregroundColor: Theme.of(context).colorScheme.onSurface,
  textStyle: Theme.of(context).textTheme.titleMedium,
);
