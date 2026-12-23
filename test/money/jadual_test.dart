import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'package:share2_money/app/reminders.dart';
import 'package:share2_money/money/dates.dart';
import 'package:share2_money/money/jadual.dart';

const tue = 2, thu = 8, sat = 32, sun = 64;

void main() {
  group('weekday bits', () {
    test('Monday is 1 and Sunday is 64', () {
      expect(weekdayBit(DateTime.monday), 1);
      expect(weekdayBit(DateTime.sunday), 64);
    });

    test('toggle on and off', () {
      var d = toggleWeekday(0, DateTime.tuesday);
      d = toggleWeekday(d, DateTime.saturday);
      expect(d, tue + sat);
      expect(sellsOn(d, DateTime.saturday), isTrue);
      expect(sellsOn(d, DateTime.monday), isFalse);
      expect(toggleWeekday(d, DateTime.tuesday), sat);
    });

    test('days text in the chosen language, Monday first', () {
      expect(daysText(sun + tue), 'Tue, Sun');
      expect(daysText(0), '');
    });
  });

  test('clock text', () {
    expect(clockText(23 * 60), '11:00pm');
    expect(clockText(30), '12:30am');
    expect(clockText(12 * 60 + 5), '12:05pm');
    expect(clockText(9 * 60), '9:00am');
  });

  test('places on a night follow the weekday', () {
    const places = [
      JadualPlace(id: 1, name: 'Taman Melati', days: tue + sun),
      JadualPlace(id: 2, name: 'Setia Jaya', days: thu),
    ];
    // 15 Dec 2026 is a Tuesday.
    expect(placesOnJadual(places, day(2026, 12, 15)).map((p) => p.id), [1]);
    expect(placesOnJadual(places, day(2026, 12, 17)).map((p) => p.id), [2]);
    expect(placesOnJadual(places, day(2026, 12, 16)), isEmpty);
  });

  group('reminder slots', () {
    test('30 minutes before closing, on each jadual day', () {
      final slots = reminderSlots(const [
        JadualPlace(
          id: 1,
          name: 'Taman Melati',
          days: tue + sun,
          closesAt: 1380,
        ),
      ]);
      expect(slots, const [
        ReminderSlot(weekday: 2, minutes: 1350, places: ['Taman Melati']),
        ReminderSlot(weekday: 7, minutes: 1350, places: ['Taman Melati']),
      ]);
    });

    test('a pasar closing after midnight reminds on the next day', () {
      // Saturday night, closes 12:15am Sunday: remind 11:45pm Saturday.
      expect(
        reminderSlots(const [
          JadualPlace(id: 1, name: 'Bazar', days: sat, closesAt: 15),
        ]),
        const [
          ReminderSlot(weekday: 6, minutes: 1425, places: ['Bazar']),
        ],
      );
      // Sunday night, closes 1:00am: remind 12:30am Monday.
      expect(
        reminderSlots(const [
          JadualPlace(id: 1, name: 'Bazar', days: sun, closesAt: 60),
        ]),
        const [
          ReminderSlot(weekday: 1, minutes: 30, places: ['Bazar']),
        ],
      );
    });

    test('places closing together share one reminder', () {
      final slots = reminderSlots(const [
        JadualPlace(id: 1, name: 'A', days: thu, closesAt: 1380),
        JadualPlace(id: 2, name: 'B', days: thu, closesAt: 1380),
      ]);
      expect(slots, hasLength(1));
      expect(slots.single.places, ['A', 'B']);
    });

    test('no days or no closing time: no reminder', () {
      expect(
        reminderSlots(const [
          JadualPlace(id: 1, name: 'A', days: 0, closesAt: 1380),
          JadualPlace(id: 2, name: 'B', days: thu),
        ]),
        isEmpty,
      );
    });

    test('ids differ per weekday and time', () {
      const a = ReminderSlot(weekday: 2, minutes: 1350, places: []);
      const b = ReminderSlot(weekday: 7, minutes: 1350, places: []);
      expect(a.id, isNot(b.id));
    });

    test('the message names the place and promises nothing', () {
      final t = reminderText(
        const ReminderSlot(weekday: 2, minutes: 1350, places: ['Taman Melati']),
      );
      expect(t.body, contains('Taman Melati'));
      expect(t.body.toLowerCase(), isNot(contains('more')));
    });
  });

  group('next reminder time', () {
    setUpAll(tzdata.initializeTimeZones);

    test('later this week, or next week once passed', () {
      final kl = tz.getLocation('Asia/Kuala_Lumpur');
      // Wednesday 16 Dec 2026, 7pm.
      final now = tz.TZDateTime(kl, 2026, 12, 16, 19);
      const thursday = ReminderSlot(weekday: 4, minutes: 1350, places: []);
      expect(nextAt(now, thursday), tz.TZDateTime(kl, 2026, 12, 17, 22, 30));
      const wedEarlier = ReminderSlot(weekday: 3, minutes: 18 * 60, places: []);
      expect(nextAt(now, wedEarlier), tz.TZDateTime(kl, 2026, 12, 23, 18));
      const wedLater = ReminderSlot(weekday: 3, minutes: 22 * 60, places: []);
      expect(nextAt(now, wedLater), tz.TZDateTime(kl, 2026, 12, 16, 22));
    });

    test('set ahead week by week, tonight skipped once packed up', () {
      final kl = tz.getLocation('Asia/Kuala_Lumpur');
      final now = tz.TZDateTime(kl, 2026, 12, 16, 19);
      const wed = ReminderSlot(weekday: 3, minutes: 22 * 60, places: []);
      final times = reminderTimes(now, wed);
      expect(times, hasLength(reminderWeeks));
      expect(times.first, tz.TZDateTime(kl, 2026, 12, 16, 22));
      expect(times[1], tz.TZDateTime(kl, 2026, 12, 23, 22));
      expect(times.last, tz.TZDateTime(kl, 2027, 1, 20, 22));
      final skipped = reminderTimes(
        now,
        wed,
        notBefore: tz.TZDateTime(kl, 2026, 12, 17, 4),
      );
      expect(skipped.first, tz.TZDateTime(kl, 2026, 12, 23, 22));
    });

    test('tonight packed up: tonight\'s reminder waits a week', () {
      final kl = tz.getLocation('Asia/Kuala_Lumpur');
      final now = tz.TZDateTime(kl, 2026, 12, 16, 19);
      final endOfTonight = tz.TZDateTime(kl, 2026, 12, 17, 4);
      const wedLater = ReminderSlot(weekday: 3, minutes: 22 * 60, places: []);
      expect(
        nextAt(now, wedLater, notBefore: endOfTonight),
        tz.TZDateTime(kl, 2026, 12, 23, 22),
      );
      // A stall closing after midnight: its reminder is on Thursday 0:30.
      const thuEarly = ReminderSlot(weekday: 4, minutes: 30, places: []);
      expect(
        nextAt(now, thuEarly, notBefore: endOfTonight),
        tz.TZDateTime(kl, 2026, 12, 24, 0, 30),
      );
      // Tomorrow night is not touched.
      const thursday = ReminderSlot(weekday: 4, minutes: 1350, places: []);
      expect(
        nextAt(now, thursday, notBefore: endOfTonight),
        tz.TZDateTime(kl, 2026, 12, 17, 22, 30),
      );
    });
  });

  test('rest reasons round-trip, unknown is none', () {
    for (final r in RestReason.values) {
      expect(RestReason.of(r.key), r);
    }
    expect(RestReason.of('banjir'), RestReason.none);
  });
}
