import 'dart:math';

import 'package:flutter/material.dart';

/// Any page with its main button always at the bottom, where the thumb is.
class PinnedAction extends StatelessWidget {
  const PinnedAction({super.key, required this.child, required this.action});
  final Widget child;
  final Widget action;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Column(
      children: [
        Expanded(child: child),
        Padding(padding: _barPadding, child: action),
      ],
    ),
  );
}

const _barPadding = EdgeInsets.fromLTRB(20, 8, 20, 16);

/// The same bar for a page's bottomNavigationBar, so a message at the bottom
/// ("Bill saved") shows above the button instead of over it.
class PinnedBar extends StatelessWidget {
  const PinnedBar({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: _barPadding,
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    ),
  );
}

/// A [PinnedAction] page made of a few [groups], spread over the page, the
/// last one just above the button. When they don't fit, they scroll.
class BottomActionPage extends StatelessWidget {
  const BottomActionPage({
    super.key,
    required this.groups,
    required this.action,
    this.fromBottom = false,
    this.side = 20,
    this.spread = true,
  });
  final List<List<Widget>> groups;
  final Widget action;

  /// When it doesn't fit, show the last group first instead of the top.
  final bool fromBottom;

  /// The space left and right of the groups.
  final double side;

  /// Spread the groups over the page. Off: they sit one under the other
  /// from the top, with no empty gap between them.
  final bool spread;

  @override
  Widget build(BuildContext context) {
    final padding = EdgeInsets.fromLTRB(side, 12, side, 8);
    return PinnedAction(
      action: action,
      child: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          padding: padding,
          reverse: fromBottom,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: max(0, box.maxHeight - padding.vertical),
            ),
            child: Column(
              mainAxisAlignment: spread
                  ? MainAxisAlignment.spaceBetween
                  : MainAxisAlignment.start,
              children: [
                for (final (i, g) in groups.indexed) ...[
                  if (!spread && i > 0) const SizedBox(height: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: g,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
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
