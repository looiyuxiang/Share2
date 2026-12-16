import 'categories.dart';
import 'dates.dart';

/// Key the HTML used to spot a statement row that was already uploaded:
/// date, amount, in or out, and the first 12 letters of the description.
String statementKey(DateTime date, int sen, Direction dir, String description) {
  final d = dayOf(date);
  final desc = description.toLowerCase();
  return '${d.year}-${d.month}-${d.day}|$sen|${dir.name}|'
      '${desc.length > 12 ? desc.substring(0, 12) : desc}';
}

enum QrSource { screenshot, statement, hand }

class QrSeen {
  const QrSeen({
    required this.id,
    required this.at,
    required this.sen,
    required this.dir,
    required this.source,
    this.hasTime = true,
  });
  final String id;

  /// When it happened. If [hasTime] is false only the date is known.
  final DateTime at;
  final int sen;
  final Direction dir;
  final QrSource source;
  final bool hasTime;
}

/// How close two times must be to look like the same payment.
const sameTimeWindow = Duration(minutes: 5);

/// QR payments already saved that may be the same payment as [incoming],
/// from any source (TNG screenshot or e-wallet statement). The app asks the
/// seller instead of deciding: two RM5.00 cups at 9:01 are possible.
/// The HTML only checked statements against statements, so a payment added
/// from both a screenshot and a statement was counted twice.
List<QrSeen> possibleDuplicates(QrSeen incoming, Iterable<QrSeen> saved) => [
  for (final s in saved)
    if (s.id != incoming.id &&
        s.sen == incoming.sen &&
        s.dir == incoming.dir &&
        dayOf(s.at) == dayOf(incoming.at) &&
        (!s.hasTime ||
            !incoming.hasTime ||
            s.at.difference(incoming.at).abs() <= sameTimeWindow))
      s,
];
