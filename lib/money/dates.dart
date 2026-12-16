/// Days are DateTime.utc(y, m, d) at midnight, so adding days never trips
/// over time zones.
DateTime day(int y, int m, int d) => DateTime.utc(y, m, d);

DateTime dayOf(DateTime t) => DateTime.utc(t.year, t.month, t.day);

DateTime addDays(DateTime d, int n) => DateTime.utc(d.year, d.month, d.day + n);

int daysInMonth(int y, int m) => DateTime.utc(y, m + 1, 0).day;

bool sameMonth(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month;

/// A pasar malam night runs past midnight. A QR payment between midnight and
/// [nightEndsHour] belongs to the night before.
const nightEndsHour = 4;

DateTime nightDateFor(DateTime at) {
  final d = dayOf(at);
  return at.hour < nightEndsHour ? addDays(d, -1) : d;
}

/// Night dates are stored as 'YYYY-MM-DD'.
String nightKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

DateTime parseNightKey(String key) {
  final p = key.split('-');
  return DateTime.utc(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}
