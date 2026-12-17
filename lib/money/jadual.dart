import 'dates.dart';

/// The weekly jadual: which places you sell at on which weekday, and when
/// each one closes. Pure logic, so it can be tested without a phone.
///
/// Weekdays are stored as bits: Monday 1, Tuesday 2, Wednesday 4,
/// Thursday 8, Friday 16, Saturday 32, Sunday 64 (DateTime.weekday - 1).

/// The bit for [weekday] (DateTime.monday .. DateTime.sunday).
int weekdayBit(int weekday) => 1 << (weekday - 1);

bool sellsOn(int days, int weekday) => days & weekdayBit(weekday) != 0;

/// [days] with [weekday] switched on or off.
int toggleWeekday(int days, int weekday) => days ^ weekdayBit(weekday);

/// Short BM day names, Monday first.
const weekdayShort = ['Isn', 'Sel', 'Rab', 'Kha', 'Jum', 'Sab', 'Ahd'];

/// Full BM day names, Monday first.
const weekdayLong = [
  'Isnin',
  'Selasa',
  'Rabu',
  'Khamis',
  'Jumaat',
  'Sabtu',
  'Ahad',
];

/// 'Isn, Rab, Sab', or '' when no day is set.
String daysText(int days) => [
  for (var w = DateTime.monday; w <= DateTime.sunday; w++)
    if (sellsOn(days, w)) weekdayShort[w - 1],
].join(', ');

/// Minutes after midnight before [nightEndsHour] belong to the night
/// before: a pasar that closes at 00:30 closes on the same night.
bool closesAfterMidnight(int minutes) => minutes < nightEndsHour * 60;

/// '11:00pm', '12:30am'.
String clockText(int minutes) {
  final h = minutes ~/ 60 % 24, m = minutes % 60;
  final h12 = h % 12 == 0 ? 12 : h % 12;
  return '$h12:${m.toString().padLeft(2, '0')}${h < 12 ? 'am' : 'pm'}';
}

/// One place on the jadual, as the logic needs it.
class JadualPlace {
  const JadualPlace({
    required this.id,
    required this.name,
    required this.days,
    this.closesAt,
  });
  final int id;
  final String name;
  final int days;
  final int? closesAt;
}

/// The places you sell at on the night of [night], in the order given.
List<JadualPlace> placesOnJadual(List<JadualPlace> places, DateTime night) => [
  for (final p in places)
    if (sellsOn(p.days, night.weekday)) p,
];

/// How long before closing the reminder comes.
const reminderLead = 30;

/// A weekly reminder: on [weekday] at [minutes] after midnight, local time.
class ReminderSlot {
  const ReminderSlot({
    required this.weekday,
    required this.minutes,
    required this.places,
  });
  final int weekday;
  final int minutes;

  /// The places closing soon after, for the message.
  final List<String> places;

  /// A steady id per weekday and time, so re-scheduling replaces it.
  int get id => weekday * 10000 + minutes;

  @override
  bool operator ==(Object other) =>
      other is ReminderSlot &&
      other.weekday == weekday &&
      other.minutes == minutes &&
      other.places.join('|') == places.join('|');

  @override
  int get hashCode => Object.hash(weekday, minutes, places.join('|'));

  @override
  String toString() => 'ReminderSlot($weekday, $minutes, $places)';
}

/// The weekly reminders for [places]: [reminderLead] minutes before each
/// closing time, on each jadual day. A pasar that closes after midnight
/// reminds on the next calendar day. Places closing at the same time on the
/// same day share one reminder. Places with no days or no closing time are
/// left out.
List<ReminderSlot> reminderSlots(List<JadualPlace> places) {
  final byKey = <(int, int), List<String>>{};
  for (final p in places) {
    final closes = p.closesAt;
    if (closes == null || p.days == 0) continue;
    for (var w = DateTime.monday; w <= DateTime.sunday; w++) {
      if (!sellsOn(p.days, w)) continue;
      // Minutes from the start of the selling day.
      final fromStart =
          (closesAfterMidnight(closes) ? closes + 24 * 60 : closes) -
          reminderLead;
      final weekday = (w - 1 + fromStart ~/ (24 * 60)) % 7 + 1;
      final minutes = fromStart % (24 * 60);
      byKey.putIfAbsent((weekday, minutes), () => []).add(p.name);
    }
  }
  final slots = [
    for (final MapEntry(key: (w, m), value: names) in byKey.entries)
      ReminderSlot(weekday: w, minutes: m, places: names),
  ];
  slots.sort(
    (a, b) => a.weekday != b.weekday
        ? a.weekday.compareTo(b.weekday)
        : a.minutes.compareTo(b.minutes),
  );
  return slots;
}

/// Why a night was rested.
enum RestReason {
  none(''),
  hujan('hujan'),
  takBuka('takBuka');

  const RestReason(this.key);
  final String key;

  static RestReason of(String key) =>
      values.firstWhere((r) => r.key == key, orElse: () => none);
}
