import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/app/strings.dart';
import 'package:share2_money/data/database.dart';
import 'package:share2_money/data/lock_repo.dart';
import 'package:share2_money/data/stall_repo.dart';
import 'package:share2_money/money/jadual.dart';

import 'package:share2_money/features/calendar/month_grid.dart';
import '../helpers.dart';

/// testNow is Wednesday 16 Dec 2026, 7pm.
Future<void> _twoPlaces(StallRepo repo) => repo.saveSetup(
  stallName: 'Matcha Kita',
  product: 'matcha',
  places: const [
    // Tuesday and Sunday
    PlaceDraft(name: 'Taman Melati', feeSen: 1500, days: 2 + 64),
    // Wednesday, closes 11pm
    PlaceDraft(name: 'Setia Jaya', feeSen: 2000, days: 4, closesAt: 1380),
  ],
);

Future<void> _openStallDetails(WidgetTester tester) async {
  await tester.tap(find.text(S.tabMe).last);
  await settle(tester);
  await tapText(tester, S.editStall);
}

void main() {
  testWidgets('tonight follows the jadual: place picked, closing shown', (
    tester,
  ) async {
    await pumpApp(tester, seed: _twoPlaces);
    expect(
      find.text(S.tonightOnJadual('Setia Jaya (${S.closesAtText('11:00pm')})')),
      findsOneWidget,
    );
    // Start is still one tap: tonight's place on the schedule is filled in.
    expect(find.text('Setia Jaya'), findsOneWidget);
    expect(find.text('Taman Melati'), findsNothing);
    expect(find.text(S.feeLine('RM20.00')), findsOneWidget);
  });

  testWidgets('pick jadual days in stall details; they are saved', (
    tester,
  ) async {
    final db = await pumpApp(tester, seed: _twoPlaces);
    await _openStallDetails(tester);
    // Taman Melati is first: add Friday.
    await tester.tap(find.widgetWithText(FilterChip, 'Fri').first);
    await settle(tester);
    await tapText(tester, S.save);

    final places = await tester.runAsync(() => db.select(db.places).get());
    final taman = places!.firstWhere((p) => p.name == 'Taman Melati');
    expect(taman.days, 2 + 16 + 64);
    // Untouched closing time stays.
    expect(places.firstWhere((p) => p.name == 'Setia Jaya').closesAt, 1380);
  });

  testWidgets('reminder: asks permission, then sets the jadual reminders', (
    tester,
  ) async {
    final reminders = FakeReminders(allowed: false);
    await pumpApp(tester, seed: _twoPlaces, reminders: reminders);
    expect(reminders.slots, isEmpty);
    await _openStallDetails(tester);

    // Refused: the switch stays off and says why.
    await tapText(tester, S.closingReminder);
    expect(reminders.asked, 1);
    expect(find.text(S.reminderOff), findsOneWidget);
    expect(reminders.slots, isEmpty);
    await letSnackBarGo(tester);

    // Allowed: Wednesday 10:30pm for Setia Jaya. Taman Melati has no
    // closing time, so no reminder.
    reminders.allowed = true;
    await tapText(tester, S.closingReminder);
    expect(reminders.slots, const [
      ReminderSlot(weekday: 3, minutes: 1350, places: ['Setia Jaya']),
    ]);

    // Off again: every reminder is cancelled.
    await tapText(tester, S.closingReminder);
    expect(reminders.slots, isEmpty);
  });

  testWidgets('says why before the alarm page; Not now still reminds', (
    tester,
  ) async {
    final reminders = FakeReminders(onTime: false);
    await pumpApp(tester, seed: _twoPlaces, reminders: reminders);
    await _openStallDetails(tester);
    await tapText(tester, S.closingReminder);
    expect(find.text(S.onTimeWhy), findsOneWidget);
    expect(reminders.alarmPages, 0);
    expect(reminders.slots, isEmpty); // set after the answer
    await tapText(tester, S.notNow);
    expect(reminders.alarmPages, 0);
    expect(reminders.slots, hasLength(1));

    // Off and on again, and this time the page opens.
    await tapText(tester, S.closingReminder);
    await tapText(tester, S.closingReminder);
    await tapText(tester, S.openSettings);
    expect(reminders.alarmPages, 1);
    expect(reminders.slots, hasLength(1));

    // Allowed now, so it is not asked again.
    await tapText(tester, S.closingReminder);
    await tapText(tester, S.closingReminder);
    expect(find.text(S.onTimeWhy), findsNothing);
  });

  testWidgets('setting a closing time turns the reminder on and asks', (
    tester,
  ) async {
    // The emulator test found the switch was easy to miss: a seller set
    // "closes 11pm" and was never asked, so the reminder never rang.
    final reminders = FakeReminders();
    await pumpApp(tester, seed: _twoPlaces, reminders: reminders);
    await _openStallDetails(tester);
    // Taman Melati sells Tue and Sun: give it a closing time (picker's
    // first time is 11pm).
    await tapText(tester, S.setClosing);
    await tester.tap(find.text('OK'));
    await settle(tester);
    expect(reminders.asked, 1);
    await tapText(tester, S.save);

    expect(
      reminders.slots,
      unorderedEquals(const [
        ReminderSlot(weekday: 2, minutes: 1350, places: ['Taman Melati']),
        ReminderSlot(weekday: 3, minutes: 1350, places: ['Setia Jaya']),
        ReminderSlot(weekday: 7, minutes: 1350, places: ['Taman Melati']),
      ]),
    );
  });

  testWidgets('closing time first, then a day: asks once the place is ready', (
    tester,
  ) async {
    final reminders = FakeReminders(allowed: false);
    await pumpApp(
      tester,
      reminders: reminders,
      seed: (repo) => repo.saveSetup(
        stallName: 'Kuih',
        product: '',
        places: const [PlaceDraft(name: 'Bazar', feeSen: 0)],
      ),
    );
    await _openStallDetails(tester);
    await tapText(tester, S.setClosing);
    await tester.tap(find.text('OK'));
    await settle(tester);
    // No day yet, so no reminder to set.
    expect(reminders.asked, 0);
    expect(find.text(S.closingReminderNeedsJadual), findsNothing);

    await tester.tap(find.widgetWithText(FilterChip, 'Fri').first);
    await settle(tester);
    expect(reminders.asked, 1);
    // Refused: it says how to turn notifications on, and stays off.
    expect(find.text(S.reminderOff), findsOneWidget);
    await letSnackBarGo(tester);

    // Asked only once a visit.
    await tester.tap(find.widgetWithText(FilterChip, 'Sat').first);
    await settle(tester);
    expect(reminders.asked, 1);
    await tapText(tester, S.save);
    expect(reminders.slots, isEmpty);
  });

  testWidgets('a seller who already chose the switch is not asked again', (
    tester,
  ) async {
    final reminders = FakeReminders();
    await pumpApp(tester, seed: _twoPlaces, reminders: reminders);
    await _openStallDetails(tester);
    // On, then off again: the seller has decided.
    await tapText(tester, S.closingReminder);
    await tapText(tester, S.closingReminder);
    expect(reminders.asked, 1);
    await tapText(tester, S.setClosing);
    await tester.tap(find.text('OK'));
    await settle(tester);
    expect(reminders.asked, 1);
    await tapText(tester, S.save);
    expect(reminders.slots, isEmpty);
  });

  testWidgets('reminder needs a place with days and a closing time', (
    tester,
  ) async {
    final reminders = FakeReminders();
    await pumpApp(
      tester,
      reminders: reminders,
      seed: (repo) => repo.saveSetup(
        stallName: 'Kuih',
        product: '',
        places: const [PlaceDraft(name: 'Bazar', feeSen: 0)],
      ),
    );
    await _openStallDetails(tester);
    await tapText(tester, S.closingReminder);
    expect(find.text(S.closingReminderNeedsJadual), findsOneWidget);
    expect(reminders.asked, 0);
  });

  testWidgets('a rest night can say hujan; the calendar shows it', (
    tester,
  ) async {
    final db = await pumpApp(tester, seed: _twoPlaces);
    await tester.tap(find.text(S.tabCalendar).last);
    await settle(tester);
    // Tuesday 15 Dec, a jadual night.
    await tester.tap(find.bySemanticsLabel(RegExp(r'^Tue 15 Dec')));
    await settle(tester);
    await tester.tap(find.byType(DayCard));
    await settle(tester);
    await tapText(tester, S.notSelling);
    await tapText(tester, S.hujan);
    final night = await tester.runAsync(
      () => db.select(db.stallNights).getSingle(),
    );
    expect((night!.resting, night.restReason), (true, 'hujan'));

    // Unmarking clears the reason.
    await tapText(tester, S.notSelling);
    final after = await tester.runAsync(
      () => db.select(db.stallNights).getSingle(),
    );
    expect((after!.resting, after.restReason), (false, ''));
  });

  testWidgets('add a night you forgot to start, from the calendar', (
    tester,
  ) async {
    final db = await pumpApp(tester, seed: _twoPlaces);
    await tester.tap(find.text(S.tabCalendar).last);
    await settle(tester);
    await tester.tap(find.bySemanticsLabel(RegExp(r'^Tue 15 Dec')));
    await settle(tester);
    await tester.tap(find.byType(DayCard));
    await settle(tester);
    await tapText(tester, S.addMissedNight);
    // Tuesday's place on the schedule is filled in.
    expect(find.text('Taman Melati'), findsOneWidget);
    // An earlier night is added, not started tonight.
    expect(find.text(S.readyTonight), findsNothing);
    await tapText(tester, S.addThisNight);
    await typeKeys(tester, '50');
    await tapText(tester, S.addThisNight);
    // Straight on to packing up that night.
    await typeKeys(tester, '250');
    await tapText(tester, S.next);
    await tapText(tester, S.noQrTonight);
    await tapText(tester, S.nothingPaid);
    await tapText(tester, S.noGoods);

    final Stall s = (await tester.runAsync(
      () => db.select(db.stalls).getSingle(),
    ))!;
    expect(
      (s.night, s.floatStartSen, s.floatEndSen, s.feeSen),
      ('2026-12-15', 5000, 25000, 1500),
    );
    expect(find.text('RM185.00'), findsWidgets);
  });

  testWidgets('packed up tonight: tonight\'s reminder waits a week', (
    tester,
  ) async {
    final reminders = FakeReminders();
    await pumpApp(
      tester,
      reminders: reminders,
      seed: (repo) async {
        await _twoPlaces(repo);
        await LockRepo(repo.db).setClosingReminder(true);
      },
    );
    expect(reminders.slots, isNotEmpty);
    expect(reminders.notBefore, isNull);

    await startFirstNight(tester);
    // Still selling: the reminder stays for tonight.
    expect(reminders.notBefore, isNull);
    await packUpWith(tester, cash: '150');
    // Packed up: nothing rings before the night ends at 4am.
    expect(reminders.notBefore, DateTime(2026, 12, 17, 4));
    expect(reminders.slots, isNotEmpty);
  });

  testWidgets('a new place from Start is a small box, then picked', (
    tester,
  ) async {
    final db = await pumpApp(tester, seed: _twoPlaces);
    await tester.tap(find.byIcon(Icons.place_outlined));
    await settle(tester);
    await tapText(tester, S.newPlace);
    // Only a name and a fee, not the whole stall details page.
    expect(find.text(S.setupTitle), findsNothing);
    await tapText(tester, S.save);
    expect(find.text(S.needPlaceName), findsOneWidget);
    await tester.enterText(field(S.placeName), 'Bazar Ramadan');
    await tester.enterText(field(S.stallFee), '12');
    await settle(tester);
    await tapText(tester, S.save);
    expect(find.text('Bazar Ramadan'), findsOneWidget);
    expect(find.text(S.feeLine('RM12.00')), findsOneWidget);
    final places = (await tester.runAsync(() => StallRepo(db).load()))!.places;
    expect(places.map((p) => p.name), contains('Bazar Ramadan'));
  });

  testWidgets('two stalls tonight: Pack up asks QR for all stalls', (
    tester,
  ) async {
    await pumpApp(
      tester,
      seed: (repo) async {
        await _twoPlaces(repo);
        final places = (await repo.load()).places;
        for (final p in places) {
          await repo.startStall(
            night: DateTime(2026, 12, 16),
            placeId: p.id,
            floatStartSen: 5000,
            feeSen: p.feeSen,
            now: DateTime(2026, 12, 16, 18),
          );
        }
      },
    );
    await tapText(tester, S.packUp);
    await tapText(tester, 'Taman Melati');
    await typeKeys(tester, '100');
    await tapText(tester, S.next);
    expect(find.text(S.qrAskAll), findsOneWidget);
    expect(find.text(S.qrAskAllHelp), findsOneWidget);
  });
}
