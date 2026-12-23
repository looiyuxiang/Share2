import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/app/strings.dart';
import 'package:share2_money/app/reminders.dart';
import 'package:share2_money/data/database.dart';
import 'package:share2_money/money/jadual.dart';
import 'package:share2_money/data/stall_repo.dart';
import 'package:share2_money/main.dart';
import 'package:share2_money/money/categories.dart';

/// Wednesday 16 Dec 2026, 7pm.
final testNow = DateTime(2026, 12, 16, 19);

/// Pumps the whole app on an in-memory database. Returns the database so a
/// test can seed it.
Future<AppDatabase> pumpApp(
  WidgetTester tester, {
  double textScale = 1,
  DateTime? now,
  DateTime Function()? clock,
  Future<void> Function(StallRepo repo)? seed,
  List<Override> overrides = const [],
  bool narrow = false,
  FakeReminders? reminders,
}) async {
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  // 393dp wide, or 360dp: a common low-end Android width.
  tester.view.physicalSize = Size(narrow ? 990 : 1080, 2340);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);

  final db = AppDatabase(NativeDatabase.memory());
  if (seed != null) await tester.runAsync(() => seed(StallRepo(db)));
  final fixed = now ?? testNow;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(clock ?? () => fixed),
        reminderSchedulerProvider.overrideWithValue(
          reminders ?? FakeReminders(),
        ),
        ...overrides,
      ],
      child: const Share2App(),
    ),
  );
  await settle(tester);
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  });
  return db;
}

/// Lets database work finish, then settles the frames.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pumpAndSettle();
  }
}

Finder field(String label) => find.widgetWithText(TextFormField, label);

/// Scrolls the visible list until [f] is built and on screen.
Future<void> scrollTo(WidgetTester tester, Finder f) async {
  if (f.evaluate().isEmpty) {
    // It may be above: start from the top, then scroll down to it.
    await scrollToTop(tester);
  }
  if (f.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      f,
      250,
      scrollable: find.byWidget(
        find.byType(Scrollable).hitTestable().evaluate().first.widget,
      ),
      maxScrolls: 80,
    );
  }
  await tester.ensureVisible(f.last);
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text) async {
  final f = find.text(text);
  await scrollTo(tester, f);
  await tester.tap(f.last);
  await settle(tester);
}

/// Types an amount on the app's own number keys.
Future<void> typeKeys(WidgetTester tester, String amount) async {
  for (final k in amount.split('')) {
    await tester.tap(find.widgetWithText(OutlinedButton, k));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

/// The first night: no starting cash is remembered yet, so Start asks it.
Future<void> startFirstNight(WidgetTester tester, {String cash = '50'}) async {
  await tapText(tester, S.startSelling);
  await typeKeys(tester, cash);
  await tapText(tester, S.startSelling);
}

/// Answers the four pack up questions, up to the result.
Future<void> packUpWith(
  WidgetTester tester, {
  required String cash,
  String qr = '',
  String paid = '',
  String goods = '',
}) async {
  await tapText(tester, S.packUp);
  await typeKeys(tester, cash);
  await tapText(tester, S.next);
  await typeKeys(tester, qr);
  await tapText(tester, qr.isEmpty ? S.noQrTonight : S.next);
  await typeKeys(tester, paid);
  await tapText(tester, paid.isEmpty ? S.nothingPaid : S.next);
  await typeKeys(tester, goods);
  await tapText(tester, goods.isEmpty ? S.noGoods : S.seeResult);
}

/// Stall → Nights, report and stock → [item].
Future<void> openMore(WidgetTester tester, String item) async {
  await tapText(tester, S.stallMore);
  await tapText(tester, item);
}

/// A snackbar lasts 4 seconds; on a phone it's long gone by pack-up time.
Future<void> letSnackBarGo(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

Future<void> scrollToTop(WidgetTester tester) async {
  await tester.fling(
    find.byType(Scrollable).hitTestable().first,
    const Offset(0, 3000),
    5000,
  );
  await tester.pumpAndSettle();
}

/// Taps a bottom tab. ("Money" is also the calendar's switch.)
Future<void> tapTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await settle(tester);
}

/// The phone's back button: closes a sheet or leaves a screen.
Future<void> pressBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await settle(tester);
}

/// Records reminders instead of setting them on a phone.
class FakeReminders implements ReminderScheduler {
  FakeReminders({this.allowed = true, this.onTime = true});
  bool allowed;
  bool onTime;
  int alarmPages = 0;
  int asked = 0;
  List<ReminderSlot> slots = const [];
  int scheduled = 0;
  DateTime? notBefore;

  @override
  Future<bool> ringsOnTime() async => onTime;

  @override
  Future<void> openAlarmPage() async {
    alarmPages++;
    onTime = true;
  }

  @override
  Future<bool> askPermission() async {
    asked++;
    return allowed;
  }

  @override
  Future<void> schedule(List<ReminderSlot> slots, {DateTime? notBefore}) async {
    scheduled++;
    this.slots = slots;
    this.notBefore = notBefore;
  }
}

/// + → [choice].
Future<void> openAdd(WidgetTester tester, String choice) async {
  await tester.tap(find.text(S.tabAdd));
  await settle(tester);
  await tapText(tester, choice);
}

/// + → Add spending → the amount → one tap on what it was for.
Future<void> addSpending(
  WidgetTester tester,
  String amount,
  Category category,
) async {
  await openAdd(tester, S.addSpending);
  await typeKeys(tester, amount);
  await tapText(tester, S.next);
  await tapText(tester, category.label);
}

/// Adds a friend to the bill. They become the one tapping.
Future<void> addFriend(WidgetTester tester, String name) async {
  await tapText(tester, S.addFriend);
  await tester.enterText(find.byType(TextField).last, name);
  await tapText(tester, S.save);
}

/// Picks who is tapping on a bill: a name, or Everyone.
Future<void> pickPerson(WidgetTester tester, String name) async {
  final chip = find.widgetWithText(ChoiceChip, name);
  await tester.ensureVisible(chip);
  await tester.tap(chip);
  await settle(tester);
}

/// + → Split a bill → the first item, typed by hand.
Future<void> typeFirstItem(
  WidgetTester tester,
  String name,
  String price, {
  int qty = 1,
}) async {
  await openAdd(tester, S.addSplitBill);
  await tapText(tester, S.typeItems);
  await fillItem(tester, name, price, qty: qty);
}

/// Fills the item sheet and saves it.
Future<void> fillItem(
  WidgetTester tester,
  String name,
  String price, {
  int qty = 1,
}) async {
  await tester.enterText(field(S.itemName), name);
  await tester.enterText(field(S.itemPrice), price);
  await tester.enterText(field(S.itemQty), '$qty');
  await tapText(tester, S.save);
}
