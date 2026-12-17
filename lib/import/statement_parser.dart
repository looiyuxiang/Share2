/// Reads bank and e-wallet statements (CSV, or text lines from a PDF) into
/// transactions. Ported from the old HTML app's csvParse and heurParse.
/// Amounts are read from text straight into sen, never through a double.
library;

import '../money/categories.dart';
import '../money/dates.dart';

class ParsedTx {
  const ParsedTx({
    required this.date,
    required this.description,
    required this.sen,
    required this.dir,
  });
  final DateTime date;
  final String description;
  final int sen;
  final Direction dir;

  @override
  String toString() =>
      '${nightKey(date)}|$description|$sen|${dir == Direction.moneyIn ? 'in' : 'out'}';
}

/// An amount as printed: "1,234.56", "RM 12.00", "45.00 DR", "-8.00", "5.00+",
/// "-RM12.30" (e-wallets put the sign before RM; the HTML app missed that).
class Amount {
  const Amount(this.sen, {required this.negative, required this.positive});
  final int sen;

  /// Marked as money out: a minus sign or DR.
  final bool negative;

  /// Marked as money in: CR or a trailing +.
  final bool positive;
}

/// Starts at a whole number (never mid-number), takes 1,234.56 or plain
/// 1234.56, and stops at two decimals that aren't part of something longer
/// like a date "05.12.26". The HTML only allowed 1–3 digits before the
/// point without commas, so "12345.67" became "345.67" and "1000.00"
/// became "000.00" and was dropped.
final _amountText = RegExp(
  r'(?<![\d.,])(?:[+-]\s?RM\s?|RM\s?)?-?(?:\d{1,3}(?:,\d{3})+|\d+)\.\d{2}'
  r'(?!\.?\d)(?:\s?(?:CR|DR)\b|[+-])?',
  caseSensitive: false,
);

final _skip = RegExp(
  r'opening balance|closing balance|balance b/f|balance c/f|beginning balance|'
  r'ending balance|baki awal|baki akhir|brought forward|carried forward|'
  r'total debit|total credit|jumlah',
  caseSensitive: false,
);

final _inWords = RegExp(
  r'salary|gaji|deposit|credit|transfer from|trf from|tfr fr|from a/c|received|'
  r'receive|refund|interest|hibah|cashback|incoming|inward|cr adv|reload from',
  caseSensitive: false,
);

const _months = {
  'jan': 1,
  'feb': 2,
  'mar': 3,
  'apr': 4,
  'may': 5,
  'jun': 6,
  'jul': 7,
  'aug': 8,
  'sep': 9,
  'oct': 10,
  'nov': 11,
  'dec': 12,
};

Amount? parseAmount(String s) {
  final t = s.trim();
  final negative = RegExp(r'^-|-\s*$|DR', caseSensitive: false).hasMatch(t);
  final positive = RegExp(r'^\+|CR|\+\s*$', caseSensitive: false).hasMatch(t);
  final digits = t.replaceAll(
    RegExp(r'RM|CR|DR|[+,\s-]', caseSensitive: false),
    '',
  );
  final m = RegExp(r'^(\d*)(?:\.(\d*))?').firstMatch(digits);
  if (m == null || (m.group(1)!.isEmpty && (m.group(2) ?? '').isEmpty)) {
    return null;
  }
  final whole = m.group(1)!.isEmpty ? 0 : int.parse(m.group(1)!);
  final frac = m.group(2) ?? '';
  var cents = int.parse('${frac}00'.substring(0, 2));
  // Like Math.round(v * 100): a third decimal of 5 or more rounds up.
  if (frac.length > 2 && int.parse(frac[2]) >= 5) cents++;
  return Amount(whole * 100 + cents, negative: negative, positive: positive);
}

DateTime? _ymd(int y, int m, int d) {
  if (m < 1 || m > 12 || d < 1 || d > 31 || y <= 1990 || y >= 2100) return null;
  final r = DateTime.utc(y, m, d);
  // 31 Feb is not a date.
  return r.month == m ? r : null;
}

/// A date at the start of [s]: 2026-12-05, 05/12/2026, 5 Dec 2026, 5DEC,
/// 05/12 (with [yearGuess]). Returns the date and how much text it used.
(DateTime, int)? parseDateText(String s, int yearGuess) {
  final t = s.trim();
  RegExpMatch? m;
  DateTime? r;
  if ((m = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})').firstMatch(t)) != null) {
    r = _ymd(
      int.parse(m!.group(1)!),
      int.parse(m.group(2)!),
      int.parse(m.group(3)!),
    );
  } else if ((m = RegExp(
        r'^(\d{1,2})[/\-.](\d{1,2})[/\-.](\d{2,4})\b',
      ).firstMatch(t)) !=
      null) {
    var y = int.parse(m!.group(3)!);
    if (y < 100) y += 2000;
    r = _ymd(y, int.parse(m.group(2)!), int.parse(m.group(1)!));
  } else if ((m = RegExp(
        r'^(\d{1,2})[ \-]?(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*\.?[ \-,]*(\d{4}|\d{2}(?!\d|\.\d))?',
        caseSensitive: false,
      ).firstMatch(t)) !=
      null) {
    var y = m!.group(3) != null ? int.parse(m.group(3)!) : yearGuess;
    if (y < 100) y += 2000;
    r = _ymd(y, _months[m.group(2)!.toLowerCase()]!, int.parse(m.group(1)!));
  } else if ((m = RegExp(r'^(\d{1,2})/(\d{1,2})(?![/\d])').firstMatch(t)) !=
      null) {
    r = _ymd(yearGuess, int.parse(m!.group(2)!), int.parse(m.group(1)!));
  }
  return r == null ? null : (r, m!.group(0)!.length);
}

/// The year most often printed in the statement, or [fallback].
int guessYear(Iterable<String> lines, int fallback) {
  final count = <int, int>{};
  for (final m in RegExp(r'\b(20[1-3]\d)\b').allMatches(lines.join(' '))) {
    final y = int.parse(m.group(1)!);
    count[y] = (count[y] ?? 0) + 1;
  }
  if (count.isEmpty) return fallback;
  // Most often; on a tie, the earlier year (as the HTML's sort did).
  final years = count.keys.toList()..sort();
  var best = years.first;
  for (final y in years) {
    if (count[y]! > count[best]!) best = y;
  }
  return best;
}

/// Reads text lines from a PDF statement. Money in or out comes from CR/DR
/// or +/− marks, else from the running balance, else from words like
/// "salary" or "transfer from".
List<ParsedTx> parseStatementLines(
  List<String> lines, {
  required int fallbackYear,
}) {
  final yg = guessYear(lines, fallbackYear);
  final out = <_Row>[];
  int? prevBal;
  _Row? cur;
  for (final raw in lines) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    final d = parseDateText(line, yg);
    if (d == null) {
      // A wrapped description continues on the next line.
      if (cur != null &&
          line.length < 70 &&
          !_amountText.hasMatch(line) &&
          !RegExp(
            r'balance|page|statement|halaman|date|tarikh',
            caseSensitive: false,
          ).hasMatch(line)) {
        final joined = '${cur.desc} $line';
        cur.desc = joined.length > 80 ? joined.substring(0, 80) : joined;
      }
      continue;
    }
    final rest = line.substring(d.$2).trim();
    final nums = _amountText.allMatches(rest).map((m) => m.group(0)!).toList();
    if (_skip.hasMatch(rest)) {
      if (nums.isNotEmpty) {
        final b = parseAmount(nums.last);
        if (b != null) prevBal = b.negative ? -b.sen : b.sen;
      }
      cur = null;
      continue;
    }
    if (nums.isEmpty) {
      cur = null;
      continue;
    }
    final first = parseAmount(nums.first);
    if (first == null || first.sen == 0) {
      cur = null;
      continue;
    }
    // The description ends where the first amount starts (same pattern, so
    // a lowercase "rm" is cut too).
    final at = _amountText.firstMatch(rest)!.start;
    var desc = rest.substring(0, at).trim().replaceAll(RegExp(r'\s+'), ' ');
    if (desc.isEmpty) desc = 'Transaction';
    Direction? dir = first.positive
        ? Direction.moneyIn
        : first.negative
        ? Direction.moneyOut
        : null;
    final bal = nums.length >= 2 ? parseAmount(nums.last) : null;
    final bv = bal == null ? null : (bal.negative ? -bal.sen : bal.sen);
    if (dir == null && bv != null && prevBal != null) {
      final diff = bv - prevBal;
      if ((diff.abs() - first.sen).abs() <= 1) {
        dir = diff > 0 ? Direction.moneyIn : Direction.moneyOut;
      }
    }
    dir ??= _inWords.hasMatch(desc) ? Direction.moneyIn : Direction.moneyOut;
    if (bv != null) prevBal = bv;
    cur = _Row(d.$1, desc, first.sen, dir);
    out.add(cur);
  }
  return [for (final r in out) r.toTx()];
}

class _Row {
  _Row(this.date, this.desc, this.sen, this.dir);
  final DateTime date;
  String desc;
  final int sen;
  final Direction dir;
  ParsedTx toTx() =>
      ParsedTx(date: date, description: desc, sen: sen, dir: dir);
}

/// Splits CSV text into rows, guessing the separator (comma, semicolon or
/// tab) and handling quoted fields.
List<List<String>> splitCsv(String text) {
  final head = text.split(RegExp(r'\r?\n')).take(20).join('\n');
  final seps = [',', ';', '\t']
    ..sort((a, b) => head.split(b).length.compareTo(head.split(a).length));
  final sep = seps.first;
  final rows = <List<String>>[];
  var row = <String>[];
  final f = StringBuffer();
  var q = false;
  for (var i = 0; i < text.length; i++) {
    final c = text[i];
    if (q) {
      if (c == '"') {
        if (i + 1 < text.length && text[i + 1] == '"') {
          f.write('"');
          i++;
        } else {
          q = false;
        }
      } else {
        f.write(c);
      }
    } else if (c == '"') {
      q = true;
    } else if (c == sep) {
      row.add(f.toString());
      f.clear();
    } else if (c == '\n' || c == '\r') {
      if (c == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
      row.add(f.toString());
      f.clear();
      rows.add(row);
      row = [];
    } else {
      f.write(c);
    }
  }
  if (f.isNotEmpty || row.isNotEmpty) {
    row.add(f.toString());
    rows.add(row);
  }
  return rows.where((r) => r.any((x) => x.trim().isNotEmpty)).toList();
}

/// Reads a CSV export. Finds the header row (date, description, debit,
/// credit, amount) if there is one; otherwise guesses columns from the
/// first row.
List<ParsedTx> parseCsv(String text, {required int fallbackYear}) {
  final rows = splitCsv(text);
  final yg = guessYear(rows.map((r) => r.join(' ')), fallbackYear);
  int? date, desc, dr, cr, amt;
  var hi = rows.indexWhere(
    (r) =>
        r.any((c) => RegExp(r'date|tarikh', caseSensitive: false).hasMatch(c)),
  );
  if (hi >= 0) {
    for (final (i, c) in rows[hi].indexed) {
      final h = c.toLowerCase();
      if (date == null && RegExp(r'date|tarikh').hasMatch(h)) {
        date = i;
      } else if (desc == null &&
          RegExp(
            r'desc|detail|particular|transaction|narrat|reference|keterangan|merchant|remark',
          ).hasMatch(h)) {
        desc = i;
      } else if (dr == null &&
          RegExp(
            r'debit|withdraw|money out|payment|keluar|\bdr\b',
          ).hasMatch(h)) {
        dr = i;
      } else if (cr == null &&
          RegExp(r'credit|deposit|money in|masuk|\bcr\b').hasMatch(h)) {
        cr = i;
      } else if (amt == null && RegExp(r'amount|amaun|value').hasMatch(h)) {
        amt = i;
      }
    }
  } else {
    hi = -1;
    final r0 = rows.isEmpty ? const <String>[] : rows.first;
    for (final (i, c) in r0.indexed) {
      if (date == null && parseDateText(c, yg) != null) {
        date = i;
      } else if (amt == null && RegExp(r'\d\.\d{2}').hasMatch(c)) {
        amt = i;
      } else if (desc == null &&
          RegExp(r'[a-z]{3}', caseSensitive: false).hasMatch(c)) {
        desc = i;
      }
    }
  }
  if (date == null) return const [];

  String cell(List<String> r, int? i) => i != null && i < r.length ? r[i] : '';
  Amount? amountIn(List<String> r, int? i) {
    final c = cell(r, i);
    return RegExp(r'\d').hasMatch(c) ? parseAmount(c) : null;
  }

  final out = <ParsedTx>[];
  for (final r in rows.skip(hi + 1)) {
    final d = parseDateText(cell(r, date), yg);
    if (d == null) continue;
    final text =
        (desc != null
                ? cell(r, desc)
                : [
                    for (final (i, c) in r.indexed)
                      if (i != date) c,
                  ].join(' '))
            .trim()
            .replaceAll(RegExp(r'\s+'), ' ');
    if (_skip.hasMatch(text)) continue;
    int? sen;
    Direction? dir;
    final debit = amountIn(r, dr), credit = amountIn(r, cr);
    if (debit != null && debit.sen != 0) {
      sen = debit.sen;
      dir = Direction.moneyOut;
    } else if (credit != null && credit.sen != 0) {
      sen = credit.sen;
      dir = Direction.moneyIn;
    } else {
      final x = amountIn(r, amt);
      if (x != null && x.sen != 0) {
        sen = x.sen;
        dir = x.negative
            ? Direction.moneyOut
            : x.positive
            ? Direction.moneyIn
            : (_inWords.hasMatch(text)
                  ? Direction.moneyIn
                  : Direction.moneyOut);
      }
    }
    if (sen != null) {
      out.add(
        ParsedTx(
          date: d.$1,
          description: text.isEmpty ? 'Transaction' : text,
          sen: sen,
          dir: dir!,
        ),
      );
    }
  }
  return out;
}
