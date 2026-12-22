/// Text read from a photo on the phone (ML Kit), as printed rows.
///
/// A receipt prints the name on the left and the price on the right. The
/// text reader often returns them as separate pieces, so pieces at the same
/// height are put back into one row before the parsers see them.
library;

/// One piece of text the reader found, with where it sits in the photo.
class OcrLine {
  const OcrLine(this.text, this.left, this.top, this.right, this.bottom);
  final String text;
  final double left, top, right, bottom;

  double get middle => (top + bottom) / 2;
  double get height => bottom - top;

  @override
  String toString() => 'OcrLine($text @ $left,$top)';
}

/// Rows of the photo, top to bottom. Pieces whose middles are within half a
/// line of each other are one row, joined left to right with two spaces so
/// columns stay apart. A slightly tilted photo still works, because each
/// piece is compared with the last piece added to the row.
List<String> rowsOf(List<OcrLine> lines) {
  final pieces = [
    for (final l in lines)
      if (l.text.trim().isNotEmpty) l,
  ]..sort((a, b) => a.middle.compareTo(b.middle));
  final rows = <List<OcrLine>>[];
  for (final p in pieces) {
    final row = rows.isEmpty ? null : rows.last;
    if (row != null) {
      final last = row.last;
      final h = [p.height, last.height].reduce((a, b) => a < b ? a : b);
      final overlapsLeft = row.any((o) => p.left < o.right && o.left < p.right);
      if ((p.middle - last.middle).abs() <= h / 2 && !overlapsLeft) {
        row.add(p);
        continue;
      }
    }
    rows.add([p]);
  }
  return [
    for (final row in rows)
      (row..sort((a, b) => a.left.compareTo(b.left)))
          .map((p) => p.text.trim())
          .join('  '),
  ];
}
