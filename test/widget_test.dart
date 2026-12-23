import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/app/strings.dart';
import 'package:share2_money/features/calendar/calendar_screen.dart';
import 'package:share2_money/features/common/fields.dart';

import 'helpers.dart';

void main() {
  testWidgets('opens on Stall with five tabs', (tester) async {
    await pumpApp(tester);
    expect(find.text(S.stallEmpty), findsOneWidget);
    for (final tab in [
      S.tabStall,
      S.tabMoney,
      S.tabAdd,
      S.tabCalendar,
      S.tabMe,
    ]) {
      expect(find.text(tab), findsWidgets);
    }
  });

  testWidgets('tabs switch screens', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text(S.tabMoney));
    await settle(tester);
    expect(find.text(S.moneyEmptyTitle), findsOneWidget);

    await tester.tap(find.text(S.tabMe));
    await settle(tester);
    expect(find.text(S.editStall), findsOneWidget);

    await tester.tap(find.text(S.tabCalendar).last);
    await settle(tester);
    expect(find.byType(ChoiceWrap<CalendarView>), findsOneWidget);
  });

  testWidgets('+ opens the add sheet and stays on the same tab', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text(S.tabAdd));
    await settle(tester);
    expect(find.text(S.addTitle), findsOneWidget);

    await tester.tap(find.text(S.addSpending));
    await settle(tester);
    expect(find.text(S.addTitle), findsNothing);
    expect(find.text(S.spendAsk), findsOneWidget); // its own page

    // Go back: still on Stall underneath.
    await tester.tap(find.byIcon(Icons.arrow_back));
    await settle(tester);
    expect(find.text(S.spendAsk), findsNothing);
    expect(find.text(S.stallEmpty), findsOneWidget);

    // A stall choice before the stall is set up says what to do first.
    await tester.tap(find.text(S.tabAdd));
    await settle(tester);
    await tester.tap(find.text(S.addQrPayment));
    await settle(tester);
    expect(find.text(S.setUpFirst), findsOneWidget);
  });

  testWidgets('works at 200% text size without overflow', (tester) async {
    await pumpApp(tester, textScale: 2);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text(S.tabAdd));
    await settle(tester);
    expect(tester.takeException(), isNull);
  });
}
