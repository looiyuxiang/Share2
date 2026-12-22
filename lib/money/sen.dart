/// Money is always integer sen. Nothing in lib/money touches a double.
library;

/// Floor division for ints (Dart's `~/` truncates toward zero).
int floorDiv(int a, int b) {
  if (b == 0) throw ArgumentError('Division by zero');
  if (b < 0) return floorDiv(-a, -b);
  return (a - a % b) ~/ b;
}

/// a ÷ b rounded the way JavaScript's Math.round does: halves go up, toward
/// +infinity. So 5 ÷ 2 = 3 and −5 ÷ 2 = −2 (Dart's round() would give −3).
/// The old HTML app used Math.round everywhere, so "per night" on a rugi
/// month must use this to match it.
int roundDiv(int a, int b) {
  if (b == 0) throw ArgumentError('Division by zero');
  if (b < 0) return roundDiv(-a, -b);
  return floorDiv(2 * a + b, 2 * b);
}

/// a ÷ b rounded up.
int ceilDiv(int a, int b) => -floorDiv(-a, b);

/// [bp] basis points of [sen] (6% = 600), rounded like Math.round.
int percentOf(int sen, int bp) => roundDiv(sen * bp, 10000);

const _minus = '−'; // −, as in the HTML app

/// RM with 2 decimals and thousands commas: RM1,234.50, −RM5.00.
/// With [sign], positive amounts get a +: +RM5.00.
String rm(int sen, {bool sign = false}) {
  final neg = sen < 0;
  final abs = neg ? -sen : sen;
  final ringgit = (abs ~/ 100).toString();
  final cents = (abs % 100).toString().padLeft(2, '0');
  final grouped = StringBuffer();
  for (var i = 0; i < ringgit.length; i++) {
    if (i > 0 && (ringgit.length - i) % 3 == 0) grouped.write(',');
    grouped.write(ringgit[i]);
  }
  final prefix = neg ? _minus : (sign && sen > 0 ? '+' : '');
  return '${prefix}RM$grouped.$cents';
}

final _typed = RegExp(r'^(\d{1,3}(,\d{3})+|\d*)(\.(\d{0,2}))?$');

/// Reads an amount the seller typed ("12", "12.5", "1,234.50", "RM 8")
/// straight into sen, never through a double. Returns null for anything that
/// isn't a plain amount: empty, negative, more than 2 decimals, letters.
int? parseSen(String input) {
  var s = input.trim();
  if (s.toUpperCase().startsWith('RM')) s = s.substring(2).trim();
  final m = _typed.firstMatch(s);
  if (m == null) return null;
  final whole = m.group(1)!.replaceAll(',', '');
  final frac = m.group(4) ?? '';
  if (whole.isEmpty && frac.isEmpty) return null;
  if (whole.length > 13) return null;
  final ringgit = whole.isEmpty ? 0 : int.parse(whole);
  final cents = int.parse(frac.padRight(2, '0'));
  return ringgit * 100 + cents;
}

/// One press of a number key on [typed], an amount like "186.5". [key] is a
/// digit, "." or [deleteKey]. A press that would not give a plain amount
/// (a second point, a third decimal, over RM999,999) changes nothing.
String typeAmount(String typed, String key) {
  if (key == deleteKey) {
    return typed.isEmpty ? typed : typed.substring(0, typed.length - 1);
  }
  if (key == '.') {
    if (typed.contains('.')) return typed;
    return '${typed.isEmpty ? '0' : typed}.';
  }
  final point = typed.indexOf('.');
  if (point >= 0) return typed.length - point > 2 ? typed : '$typed$key';
  if (typed == '0') return key;
  return typed.length >= 6 ? typed : '$typed$key';
}

const deleteKey = 'delete';

/// What the seller is typing, with thousands commas: "1234.5" → "1,234.5".
String groupTyped(String typed) {
  final parts = typed.split('.');
  final whole = parts.first.replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (m) => '${m[1]},',
  );
  return parts.length == 1 ? whole : '$whole.${parts[1]}';
}
