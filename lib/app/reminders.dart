import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../data/lock_repo.dart';
import '../data/stall_repo.dart';
import '../money/dates.dart';
import '../money/jadual.dart';
import 'strings.dart';

/// Sets the phone's weekly closing-time reminders. Behind an interface so
/// tests never touch the phone's notifications.
abstract class ReminderScheduler {
  /// Asks Android for permission to show notifications (Android 13+).
  /// True if allowed.
  Future<bool> askPermission();

  /// Whether reminders ring on time. Without "Alarms and reminders" Android
  /// may ring up to an hour late.
  Future<bool> ringsOnTime();

  /// Opens Android's "Alarms and reminders" page, and waits for the seller to
  /// come back. Say why first: the page itself does not.
  Future<void> openAlarmPage();

  /// Replaces every reminder with [slots]. An empty list cancels them all.
  /// A slot due before [notBefore] starts a week later instead: tonight is
  /// already packed up, so its reminder must not ring.
  Future<void> schedule(List<ReminderSlot> slots, {DateTime? notBefore});
}

/// The text of a reminder.
({String title, String body}) reminderText(ReminderSlot s) =>
    (title: S.reminderTitle, body: S.reminderBody(s.places));

/// The real one, on the phone. Uses exact alarms when the seller allows
/// "Alarms and reminders": an inexact alarm may ring up to an hour late,
/// after the stall has closed. Without that permission it falls back to
/// inexact, so a reminder still comes.
class PhoneReminders implements ReminderScheduler {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  Future<void> _init() async {
    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      // Every seller is in Malaysia for now.
      tz.setLocalLocation(tz.getLocation('Asia/Kuala_Lumpur'));
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        // A plain white coin. Android draws small notification icons from
        // their shape only, so the full-colour launcher icon would show as a
        // blank square. Kept from shrinking by res/raw/keep.xml.
        android: AndroidInitializationSettings('@drawable/ic_stat_coin'),
      ),
    );
  }

  Future<void> get _initOnce => _ready ??= _init();

  @override
  Future<bool> askPermission() async {
    try {
      await _initOnce;
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await android?.requestNotificationsPermission() ?? true;
    } catch (e) {
      debugPrint('Reminder permission failed: $e');
      return false;
    }
  }

  @override
  Future<bool> ringsOnTime() async {
    try {
      await _initOnce;
      return await _plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.canScheduleExactNotifications() ??
          true;
    } catch (e) {
      debugPrint('Alarm check failed: $e');
      return true;
    }
  }

  @override
  Future<void> openAlarmPage() async {
    try {
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestExactAlarmsPermission();
    } catch (e) {
      debugPrint('Alarm page failed: $e');
    }
  }

  @override
  Future<void> schedule(List<ReminderSlot> slots, {DateTime? notBefore}) async {
    try {
      await _initOnce;
      await _plugin.cancelAll();
      final now = tz.TZDateTime.now(tz.local);
      final from = notBefore == null
          ? null
          : tz.TZDateTime.from(notBefore, tz.local);
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final exact = await android?.canScheduleExactNotifications() ?? false;
      for (final s in slots) {
        final text = reminderText(s);
        for (final (k, at) in reminderTimes(now, s, notBefore: from).indexed) {
          await _plugin.zonedSchedule(
            id: s.id * 10 + k,
            title: text.title,
            body: text.body,
            scheduledDate: at,
            notificationDetails: NotificationDetails(
              android: AndroidNotificationDetails(
                'closing',
                S.reminderChannel,
                channelDescription: S.reminderChannelHelp,
              ),
            ),
            androidScheduleMode: exact
                ? AndroidScheduleMode.exactAllowWhileIdle
                : AndroidScheduleMode.inexactAllowWhileIdle,
          );
        }
      }
    } catch (e) {
      // A reminder that fails to set must never stop the app.
      debugPrint('Reminders failed: $e');
    }
  }
}

/// A browser can't ring when the page is closed. The switch is hidden there.
class NoReminders implements ReminderScheduler {
  const NoReminders();
  @override
  Future<bool> askPermission() async => false;
  @override
  Future<bool> ringsOnTime() async => true;
  @override
  Future<void> openAlarmPage() async {}
  @override
  Future<void> schedule(
    List<ReminderSlot> slots, {
    DateTime? notBefore,
  }) async {}
}

/// How many weeks of reminders are set ahead. They are set again each time
/// the app opens, so they only stop after this many weeks without opening it.
const reminderWeeks = 6;

/// The times [s] rings over the next [reminderWeeks] weeks, the first not
/// before [notBefore]. One-off alarms, not a weekly repeat: Android's weekly
/// repeat always starts this week, so a night already packed up would still
/// ring.
List<tz.TZDateTime> reminderTimes(
  tz.TZDateTime now,
  ReminderSlot s, {
  tz.TZDateTime? notBefore,
}) {
  final first = nextAt(now, s, notBefore: notBefore);
  return [
    for (var k = 0; k < reminderWeeks; k++)
      tz.TZDateTime(
        first.location,
        first.year,
        first.month,
        first.day + 7 * k,
        first.hour,
        first.minute,
      ),
  ];
}

/// The next time after [now] (and not before [notBefore]) that falls on
/// [s]'s weekday and time.
tz.TZDateTime nextAt(
  tz.TZDateTime now,
  ReminderSlot s, {
  tz.TZDateTime? notBefore,
}) {
  if (notBefore != null && notBefore.isAfter(now)) {
    now = notBefore.subtract(const Duration(seconds: 1));
  }
  var at = tz.TZDateTime(
    now.location,
    now.year,
    now.month,
    now.day,
    s.minutes ~/ 60,
    s.minutes % 60,
  );
  while (at.weekday != s.weekday || !at.isAfter(now)) {
    at = tz.TZDateTime(
      now.location,
      at.year,
      at.month,
      at.day + 1,
      at.hour,
      at.minute,
    );
  }
  return at;
}

final reminderSchedulerProvider = Provider<ReminderScheduler>(
  (ref) => kIsWeb ? const NoReminders() : PhoneReminders(),
);

/// When tonight is packed up and no stall is still open: the end of tonight
/// (4am), so tonight's reminder is skipped. Otherwise null.
DateTime? doneUntil(StallSnapshot snap, DateTime now) {
  final night = nightDateFor(now);
  final key = nightKey(night);
  final open = snap.stalls.any((s) => s.floatEndSen == null);
  final packed = snap.stalls.any(
    (s) => s.night == key && s.floatEndSen != null,
  );
  if (open || !packed) return null;
  return DateTime(night.year, night.month, night.day + 1, nightEndsHour);
}

/// The reminders this phone should have, the language of their words and
/// the end of tonight when it is already packed up, or null while loading.
final wantedRemindersProvider =
    Provider<
      ({List<ReminderSlot> slots, String language, DateTime? notBefore})?
    >((ref) {
      final settings = ref.watch(deviceSettingsProvider).value;
      final snap = ref.watch(stallSnapshotProvider).value;
      if (settings == null || snap == null) return null;
      final lang = ref.watch(languageProvider).code;
      if (!settings.closingReminder || !snap.profile.stallSetUp) {
        return (slots: const <ReminderSlot>[], language: lang, notBefore: null);
      }
      return (
        slots: reminderSlots(snap.jadual),
        language: lang,
        notBefore: doneUntil(snap, ref.watch(clockProvider)()),
      );
    });

/// Keeps the phone's reminders in step with the jadual, the switch and the
/// language: a reminder already set is set again in the new language.
void keepRemindersInStep(WidgetRef ref) {
  ref.listenManual(wantedRemindersProvider, (before, now) {
    if (now == null) return;
    if (before != null &&
        before.language == now.language &&
        before.notBefore == now.notBefore &&
        listEquals(before.slots, now.slots)) {
      return;
    }
    ref
        .read(reminderSchedulerProvider)
        .schedule(now.slots, notBefore: now.notBefore);
  }, fireImmediately: true);
}
