import 'package:flutter/material.dart';

/// Big choices, two in a row; one in a row at large text, or when the longest
/// word would be cut in two.
class TileGrid extends StatelessWidget {
  const TileGrid({super.key, required this.tiles, this.oneInARow = false});
  final List<BigTile> tiles;

  /// For long words.
  final bool oneInARow;

  static const _gap = 8.0;

  /// Whether every word fits in half a row. Pages and sheets have 20 on each
  /// side. A LayoutBuilder can't be used inside the pages that size to fit.
  bool _wordsFit(BuildContext context) {
    final half = (MediaQuery.sizeOf(context).width - 40 - _gap) / 2;
    final style = DefaultTextStyle.of(
      context,
    ).style.merge(Theme.of(context).textTheme.titleSmall);
    return tiles.every((t) {
      final words = TextPainter(
        text: TextSpan(text: t.label, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final widest = words.minIntrinsicWidth;
      words.dispose();
      return widest <= half - BigTile.besideText;
    });
  }

  @override
  Widget build(BuildContext context) {
    final n =
        oneInARow ||
            MediaQuery.textScalerOf(context).scale(16) > 21 ||
            !_wordsFit(context)
        ? 1
        : 2;
    return Column(
      children: [
        for (var i = 0; i < tiles.length; i += n)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var j = i; j < i + n; j++) ...[
                    if (j > i) const SizedBox(width: _gap),
                    Expanded(
                      child: j < tiles.length ? tiles[j] : const SizedBox(),
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// One tap, one choice: a big button with a picture and a word.
class BigTile extends StatelessWidget {
  const BigTile({
    super.key,
    required this.icon,
    required this.label,
    this.note,
    required this.onTap,
  });
  final IconData icon;
  final String label;

  /// One smaller line under the word, for a choice that needs explaining.
  final String? note;
  final VoidCallback? onTap;

  static const _side = 12.0, _icon = 24.0, _space = 8.0;

  /// The room a tile needs next to its word, with a little to spare.
  static const besideText = _side * 2 + _icon + _space + 2;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 56),
        padding: const EdgeInsets.symmetric(horizontal: _side, vertical: 8),
        backgroundColor: scheme.surfaceContainer,
        foregroundColor: scheme.onSurface,
        side: BorderSide(color: scheme.outline),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: Theme.of(context).textTheme.titleSmall,
      ),
      onPressed: onTap,
      child: Row(
        children: [
          Icon(icon, size: _icon, color: scheme.primary),
          const SizedBox(width: _space),
          Expanded(
            child: note == null
                ? Text(label)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label),
                      const SizedBox(height: 2),
                      Text(note!, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
