import 'package:flutter/material.dart';

/// Big choices, two in a row; one in a row at large text.
class TileGrid extends StatelessWidget {
  const TileGrid({super.key, required this.tiles, this.oneInARow = false});
  final List<BigTile> tiles;

  /// For long words.
  final bool oneInARow;

  @override
  Widget build(BuildContext context) {
    final n = oneInARow || MediaQuery.textScalerOf(context).scale(16) > 21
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
                    if (j > i) const SizedBox(width: 8),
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
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 56),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        backgroundColor: scheme.surfaceContainer,
        foregroundColor: scheme.onSurface,
        side: BorderSide(color: scheme.outline),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: Theme.of(context).textTheme.titleSmall,
      ),
      onPressed: onTap,
      child: Row(
        children: [
          Icon(icon, color: scheme.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
        ],
      ),
    );
  }
}
