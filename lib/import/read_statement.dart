import 'dart:convert';
import 'dart:typed_data';

import 'statement_parser.dart';

/// Reads a PDF's text lines. Throws PdfLockedException when a password is
/// needed or wrong. Swapped out in tests.
typedef PdfLineReader =
    Future<List<String>> Function(Uint8List bytes, {String? password});

class StatementProblem implements Exception {
  const StatementProblem(this.kind);
  final StatementProblemKind kind;
}

enum StatementProblemKind { wrongType, scanned, nothingFound }

/// Reads a statement file into rows. PDFs give text lines; CSV and TXT
/// give text. Throws [StatementProblem] when there is nothing to use.
Future<List<ParsedTx>> readStatement(
  String name,
  Uint8List bytes, {
  required PdfLineReader readPdf,
  required int fallbackYear,
  String? password,
}) async {
  final lower = name.toLowerCase();
  List<ParsedTx> rows;
  if (lower.endsWith('.pdf')) {
    final lines = await readPdf(bytes, password: password);
    rows = parseStatementLines(lines, fallbackYear: fallbackYear);
    if (rows.isEmpty && lines.join().trim().length < 40) {
      throw const StatementProblem(StatementProblemKind.scanned);
    }
  } else if (lower.endsWith('.csv') || lower.endsWith('.txt')) {
    var text = utf8.decode(bytes, allowMalformed: true);
    if (text.startsWith('﻿')) text = text.substring(1);
    rows = parseCsv(text, fallbackYear: fallbackYear);
  } else {
    throw const StatementProblem(StatementProblemKind.wrongType);
  }
  if (rows.isEmpty) {
    throw const StatementProblem(StatementProblemKind.nothingFound);
  }
  return rows;
}
