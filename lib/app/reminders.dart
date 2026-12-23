import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../data/lock_repo.dart';
import '../data/stall_repo.dart';
import '../money/jadual.dart';
import 'strings.dart';

/// Sets the phone's weekly closing-time reminders. Behind an interface so
/// tests never touch the phone's notifications.
abstract class ReminderScheduler {
  /// Asks Android for permission to show notifications (Android 13+).
  /// True if allowed.
  Future<bool> askPermission();

  /// Replaces every reminder with [slots]. An empty list cancels them all.
  Future<void> schedule(List<ReminderSlot> slots);
}

/// The text of a reminder.
({String title, String body}) reminderText(ReminderSlot s) =>
    (title: S.reminderTitle, body: S.reminderBody(s.places));

/// The real one, on the phone. Uses inexact alarms, so the app never needs
/// the "Alarms and reminders" permission; the reminder may come a few
/// minutes late, which is fine for packing up.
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
  Future<void> schedule(List<ReminderSlot> slots) async {
    try {
      await _initOnce;
      await _plugin.cancelAll();
      final now = tz.TZDateTime.now(tz.local);
      for (final s in slots) {
        final text = reminderText(s);
        await _plugin.zonedSchedule(
          id: s.id,
          title: text.title,
          body: text.body,
          scheduledDate: nextAt(now, s),
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              'closing',
              S.reminderChannel,
              channelDescription: S.reminderChannelHelp,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        );
      }
    } catch (e) {
      // A reminder that fails to set must never stop the app.
      debugPrint('Reminders failed: $e');
    }
  }
}

/// The next time on or after [now] that falls on [s]'s weekday and time.
tz.TZDateTime nextAt(tz.TZDateTime now, ReminderSlot s) {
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
  (ref) => PhoneReminders(),
);

/// The reminders this phone should have, and the language of their words,
/// or null while still loading.
final wantedRemindersProvider =
    Provider<({List<ReminderSlot> slots, String language})?>((ref) {
      final settings = ref.watch(deviceSettingsProvider).value;
      final snap = ref.watch(stallSnapshotProvider).value;
      if (settings == null || snap == null) return null;
      final lang = ref.watch(languageProvider).code;
      if (!settings.closingReminder || !snap.profile.stallSetUp) {
        return (slots: const <ReminderSlot>[], language: lang);
      }
      return (slots: reminderSlots(snap.jadual), language: lang);
    });

/// Keeps the phone's reminders in step with the jadual, the switch and the
/// language: a reminder already set is set again in the new language.
void keepRemindersInStep(WidgetRef ref) {
  ref.listenManual(wantedRemindersProvider, (before, now) {
    if (now == null) return;
    if (before != null &&
        before.language == now.language &&
        listEquals(before.slots, now.slots)) {
      return;
    }
    ref.read(reminderSchedulerProvider).schedule(now.slots);
  }, fireImmediately: true);
}
