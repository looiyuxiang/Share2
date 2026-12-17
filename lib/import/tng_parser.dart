/// Reads a screenshot of an e-wallet's transaction history (Touch 'n Go
/// eWallet first; DuitNow QR in bank apps looks alike), as rows of text,
/// into payments. Amounts go straight into sen.
///
/// Each payment is an amount with a sign (+RM8.00 in, -RM12.50 out), a
/// description beside or above it, and a date and time near it ("17 Dec
/// 2026, 7:45 PM", "Today 19:45", or a day heading above a list of times).
/// The seller ticks which ones to add before anything is saved.
/// TO TUNE with real screenshots: see PROGRESS.md.
library;

class ScreenshotPayment {
  const ScreenshotPayment({
    required this.at,
    required this.hasTime,
    required this.description,
    required this.sen,
    required this.moneyIn,
  });
  final DateTime at;
  final bool hasTime;
  final String description;
  final int sen;
  final bool moneyIn;

  /// Same payment read twice (two screenshots that overlap).
  String get key => '$at|$hasTime|$sen|$moneyIn|${description.toLowerCase()}';

  @override
  bool operator ==(Object other) =>
      other is ScreenshotPayment && other.key == key;

  @override
  int get hashCode => key.hashCode;

  @override
  String toString() =>
      '${moneyIn ? '+' : '-'}$sen $description @ $at${hasTime ? '' : ' (no time)'}';
}

class ScreenshotRead {
  const ScreenshotRead({this.payments = const [], this.skipped = 0});
  final List<ScreenshotPayment> payments;

  /// Amounts left out: failed or cancelled payments, or ones with no date.
  final int skipped;
}

final _amount = RegExp(
  r'([+-])?\s?RM\s?(\d{1,3}(?:,\d{3})+|\d+)[.,](\d{2})(?!\d)(?:\s?([+-]))?|'
  r'([+-])\s?(\d{1,3}(?:,\d{3})+|\d+)\.(\d{2})(?!\d)',
  caseSensitive: false,
);

RegExp _words(String w) => RegExp('\\b(?:$w)\\b', caseSensitive: false);

final _failed = _words(
  r'fail(?:ed)?|unsuccessful|gagal|cancell?ed|dibatalkan|declined|rejected|'
  r'reversed|expired',
);
final _notPayment = _words(
  r'balance|baki|total|jumlah|limit|available|wallet\s*balance|go\s*\+',
);
final _status = _words(
  r'success(?:ful)?|berjaya|completed|selesai|pending|processing',
);
final _inWords = _words(
  r'received?|receive|terima|refund|cashback|reload|top\s*-?\s*up|from|'
  r'dari|incoming|transfer\s*in',
);

const _months = {
  'jan': 1,
  'january': 1,
  'januari': 1,
  'feb': 2,
  'february': 2,
  'februari': 2,
  'mar': 3,
  'march': 3,
  'mac': 3,
  'apr': 4,
  'april': 4,
  'may': 5,
  'mei': 5,
  'jun': 6,
  'june': 6,
  'jul': 7,
  'july': 7,
  'julai': 7,
  'aug': 8,
  'august': 8,
  'ogos': 8,
  'ogo': 8,
  'sep': 9,
  'sept': 9,
  'september': 9,
  'oct': 10,
  'october': 10,
  'okt': 10,
  'oktober': 10,
  'nov': 11,
  'november': 11,
  'dec': 12,
  'december': 12,
  'dis': 12,
  'disember': 12,
};

final _dayMonth = RegExp(
  r'\b(\d{1,2})(?:st|nd|rd|th)?\s+([A-Za-z]{3,9})\.?,?\s*(\d{4})?\b',
);
final _monthDay = RegExp(r'\b([A-Za-z]{3,9})\.?\s+(\d{1,2}),?\s*(\d{4})?\b');
final _numeric = RegExp(r'\b(\d{1,2})[/-](\d{1,2})[/-](\d{4}|\d{2})\b');
final _iso = RegExp(r'\b(\d{4})-(\d{2})-(\d{2})\b');
final _time = RegExp(
  r'\b(\d{1,2})[:.](\d{2})(?::\d{2})?\s*([AaPp]\.?[Mm]\.?)?(?![\d])',
);
final _today = _words(r'today|hari\s*ini');
final _yesterday = _words(r'yesterday|semalam');

/// A day, a time or both, found in [row]. [today] fills a missing year:
/// the latest such date not after today.
({DateTime? day, (int, int)? time}) _when(String row, DateTime today) {
  final t0 = DateTime(today.year, today.month, today.day);
  DateTime? day;
  DateTime? fill(int d, int m, int? y) {
    if (m < 1 || m > 12 || d < 1 || d > 31) return null;
    if (y != null) {
      final r = DateTime(y < 100 ? 2000 + y : y, m, d);
      return r.month == m ? r : null;
    }
    var r = DateTime(t0.year, m, d);
    if (r.month != m) return null;
    if (r.isAfter(t0)) r = DateTime(t0.year - 1, m, d);
    return r;
  }

  int? month(String name) => _months[name.toLowerCase()];

  if (_today.hasMatch(row)) {
    day = t0;
  } else if (_yesterday.hasMatch(row)) {
    day = t0.subtract(const Duration(days: 1));
  } else if (_iso.firstMatch(row) case final m?) {
    day = fill(int.parse(m[3]!), int.parse(m[2]!), int.parse(m[1]!));
  } else if (_numeric.firstMatch(row) case final m?) {
    day = fill(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
  } else {
    for (final m in _dayMonth.allMatches(row)) {
      if (month(m[2]!) case final mo?) {
        day = fill(int.parse(m[1]!), mo, int.tryParse(m[3] ?? ''));
        break;
      }
    }
    if (day == null) {
      for (final m in _monthDay.allMatches(row)) {
        if (month(m[1]!) case final mo?) {
          day = fill(int.parse(m[2]!), mo, int.tryParse(m[3] ?? ''));
          break;
        }
      }
    }
  }

  (int, int)? time;
  // Times only outside amounts ("RM8.00" is not 8:00).
  final noAmounts = row.replaceAll(_amount, ' ');
  if (_time.firstMatch(noAmounts) case final m?) {
    var h = int.parse(m[1]!);
    final min = int.parse(m[2]!);
    final ampm = m[3]?.toLowerCase().replaceAll('.', '');
    if (ampm == 'pm' && h < 12) h += 12;
    if (ampm == 'am' && h == 12) h = 0;
    // A "." time needs am/pm, so "12.50" alone is never a time.
    final dotted = m[0]!.contains('.') && !m[0]!.contains(':');
    if (h < 24 && min < 60 && (!dotted || ampm != null)) time = (h, min);
  }
  return (day: day, time: time);
}

bool _isWhen(String row, DateTime today) {
  final w = _when(row, today);
  if (w.day == null && w.time == null) return false;
  // Mostly a date: few letters besides the month and am/pm.
  final letters = row
      .replaceAll(_status, '')
      .replaceAll(
        RegExp(
          r'today|yesterday|hari ini|semalam|[ap]\.?m\.?',
          caseSensitive: false,
        ),
        '',
      )
      .replaceAll(RegExp(r'[^A-Za-z]'), '');
  return letters.length <= 9;
}

String _clean(String s) => s
    .replaceAll(_status, '')
    .replaceAll(RegExp(r'[|•·>›]+'), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

bool _hasWords(String s) => RegExp(r'[A-Za-z]{2,}').hasMatch(s);

ScreenshotRead parseScreenshot(List<String> rows, {required DateTime today}) {
  final amountRows = <int>[
    for (final (i, r) in rows.indexed)
      if (_amount.hasMatch(r) && !_notPayment.hasMatch(r)) i,
  ];
  final payments = <ScreenshotPayment>[];
  var skipped = 0;

  // Day headings ("17 Dec 2026", "Today") above lists of times.
  DateTime? headingBefore(int i) {
    for (var k = i - 1; k >= 0; k--) {
      if (amountRows.contains(k)) continue;
      final w = _when(rows[k], today);
      if (w.day != null && w.time == null && _isWhen(rows[k], today)) {
        return w.day;
      }
    }
    return null;
  }

  for (final (n, i) in amountRows.indexed) {
    final row = rows[i];
    final m = _amount.firstMatch(row)!;
    final sign = m[1] ?? m[4] ?? m[5];
    final sen = m[2] != null
        ? int.parse(m[2]!.replaceAll(',', '')) * 100 + int.parse(m[3]!)
        : int.parse(m[6]!.replaceAll(',', '')) * 100 + int.parse(m[7]!);
    final end = n + 1 < amountRows.length ? amountRows[n + 1] : rows.length;
    final prevAmount = n > 0 ? amountRows[n - 1] : -1;

    // Rows that belong to this payment: up to the next amount.
    final after = [for (var k = i + 1; k < end; k++) rows[k]];
    if (_failed.hasMatch(row) || after.take(3).any(_failed.hasMatch)) {
      skipped++;
      continue;
    }

    var desc = _clean(row.replaceFirst(m[0]!, ' '));
    final above = i - 1 > prevAmount ? rows[i - 1] : null;
    if (!_hasWords(desc) || _isWhen(desc, today)) {
      desc = above != null && !_isWhen(above, today) ? _clean(above) : '';
    }
    // A merchant name under "Payment": add it. Never a date row.
    if (after.isNotEmpty) {
      final w = _when(after.first, today);
      final extra = _clean(after.first);
      if (w.day == null && w.time == null && _hasWords(extra)) {
        desc = [desc, extra].where((s) => s.isNotEmpty).join(' · ');
      }
    }
    // Strip a date or time left in the description.
    final w0 = _when(desc, today);
    if (w0.day != null || w0.time != null) {
      desc = _clean(
        desc
            .replaceAll(_iso, '')
            .replaceAll(_numeric, '')
            .replaceAll(_time, ''),
      );
    }

    // When: on this row, then below, then above.
    DateTime? day;
    (int, int)? time;
    // A day alone after a time is the next group's heading: stop there.
    final here = _when(row.replaceFirst(m[0]!, ' '), today);
    day = here.day;
    time = here.time;
    for (final r in after) {
      if (day != null && time != null) break;
      final w = _when(r, today);
      if (w.day == null && w.time == null) continue;
      if (w.time == null && time != null && _isWhen(r, today)) break;
      day ??= w.day;
      time ??= w.time;
    }
    if (day == null && time == null && above != null) {
      final w = _when(above, today);
      day = w.day;
      time = w.time;
    }
    day ??= headingBefore(i);
    if (day == null) {
      skipped++;
      continue;
    }

    final moneyIn = sign != null ? sign == '+' : _inWords.hasMatch(desc);
    payments.add(
      ScreenshotPayment(
        at: time == null
            ? day
            : DateTime(day.year, day.month, day.day, time.$1, time.$2),
        hasTime: time != null,
        description: desc.isEmpty
            ? (moneyIn ? 'Payment received' : 'Payment')
            : (desc.length > 60 ? desc.substring(0, 60) : desc),
        sen: sen,
        moneyIn: moneyIn,
      ),
    );
  }
  return ScreenshotRead(payments: payments, skipped: skipped);
}

/// Payments from several screenshots, each once. Overlapping screenshots
/// show some payments twice, but three RM8.00 cups at 7:45 are three
/// payments: so a payment counts as many times as the screenshot showing
/// it most often. Newest first.
List<ScreenshotPayment> mergeScreenshots(
  Iterable<List<ScreenshotPayment>> screens,
) {
  final most = <String, (ScreenshotPayment, int)>{};
  for (final screen in screens) {
    final here = <String, int>{};
    for (final p in screen) {
      here[p.key] = (here[p.key] ?? 0) + 1;
    }
    for (final p in screen) {
      final n = here[p.key]!;
      if ((most[p.key]?.$2 ?? 0) < n) most[p.key] = (p, n);
    }
  }
  return [for (final (p, n) in most.values) ...List.filled(n, p)]
    ..sort((a, b) => b.at.compareTo(a.at));
}
