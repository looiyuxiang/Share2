import 'dart:typed_data';

import 'package:pdfrx/pdfrx.dart';

/// A piece of text on a PDF page and where it sits (PDF points; y goes up).
class TextPiece {
  const TextPiece(this.text, this.x, this.y);
  final String text;
  final double x;
  final double y;
}

/// Pieces whose y is within 2.5 points share a line. Lines run top to
/// bottom, pieces left to right, like the old HTML app's pdfLines.
List<String> linesFromPieces(Iterable<TextPiece> pieces) {
  final rows = <({double y, List<TextPiece> items})>[];
  for (final p in pieces) {
    if (p.text.trim().isEmpty) continue;
    var row = rows.where((r) => (r.y - p.y).abs() <= 2.5).firstOrNull;
    if (row == null) {
      row = (y: p.y, items: <TextPiece>[]);
      rows.add(row);
    }
    row.items.add(p);
  }
  rows.sort((a, b) => b.y.compareTo(a.y));
  return [
    for (final r in rows)
      (r.items..sort((a, b) => a.x.compareTo(b.x)))
          .map((i) => i.text)
          .join(' ')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim(),
  ];
}

/// The statement needs a password, or the one given was wrong.
class PdfLockedException implements Exception {
  const PdfLockedException();
}

/// Reads the text lines of every page. Scanned PDFs (pictures only) give
/// no lines. Throws [PdfLockedException] if a password is needed.
Future<List<String>> readPdfLines(Uint8List bytes, {String? password}) async {
  // Loaded on first use, not at app start.
  await pdfrxFlutterInitialize();
  final PdfDocument doc;
  try {
    var asked = false;
    doc = await PdfDocument.openData(
      bytes,
      passwordProvider: () {
        if (asked) return null;
        asked = true;
        return password;
      },
    );
  } on PdfPasswordException {
    throw const PdfLockedException();
  }
  try {
    final lines = <String>[];
    for (final page in doc.pages) {
      final text = await page.loadStructuredText();
      lines.addAll(
        linesFromPieces([
          for (final f in text.fragments)
            TextPiece(f.text, f.bounds.left, f.bounds.bottom),
        ]),
      );
    }
    return lines;
  } finally {
    await doc.dispose();
  }
}
