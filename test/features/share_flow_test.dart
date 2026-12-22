import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/app/strings.dart';

import '../helpers.dart';
import 'accessibility_test.dart' show meetsAndroidRules;

Future<void> openSplit(WidgetTester tester) async {
  await tester.tap(find.text(S.tabAdd));
  await settle(tester);
  await tapText(tester, S.addSplitBill);
}

Future<void> addFriend(WidgetTester tester, String name) async {
  await tapText(tester, S.addFriend);
  await tester.enterText(find.byType(TextField).last, name);
  await tapText(tester, S.save);
}

Future<void> tick(WidgetTester tester, String name) async {
  final chip = find.widgetWithText(FilterChip, name);
  await tester.ensureVisible(chip);
  await tester.tap(chip);
  await settle(tester);
}

/// Opens the sharing sheet of the bill's only item.
Future<void> openShareSheet(WidgetTester tester) =>
    tapText(tester, S.shareItem);

Future<void> addJug(WidgetTester tester) async {
  await tapText(tester, S.addItem);
  await tester.enterText(field(S.itemName), 'Jug');
  await tester.enterText(field(S.itemPrice), '20');
  await tapText(tester, S.save);
}

void main() {
  testWidgets('share a jug on a bill: untick who did not drink', (
    tester,
  ) async {
    await pumpApp(tester);
    await openSplit(tester);
    for (final n in ['Ali', 'Siti', 'Abu']) {
      await addFriend(tester, n);
    }
    await addJug(tester);

    await openShareSheet(tester);
    expect(find.text('RM20.00 ÷ 4 people = RM5.00 each'), findsOneWidget);
    await tick(tester, 'Abu');
    expect(
      find.text('RM20.00 ÷ 3 people = RM6.66 to RM6.67 each'),
      findsOneWidget,
    );
    await tapText(tester, S.done);

    expect(find.text(S.sharedBy(3)), findsOneWidget);
    await scrollTo(tester, find.text(S.everythingTapped));
    expect(find.text('RM6.67'), findsNWidgets(2));
    expect(find.text('RM6.66'), findsOneWidget);

    // Opening it again keeps who was ticked.
    await tapText(tester, S.changeSharers);
    final abu = tester.widget<FilterChip>(
      find.widgetWithText(FilterChip, 'Abu'),
    );
    expect(abu.selected, isFalse);
  });

  testWidgets('one person on a shared jug is pointed out; nobody is refused', (
    tester,
  ) async {
    await pumpApp(tester);
    await openSplit(tester);
    await addJug(tester);
    await openShareSheet(tester);
    // Add a friend from inside the sheet: ticked straight away.
    await addFriend(tester, 'Ali');
    expect(find.text('RM20.00 ÷ 2 people = RM10.00 each'), findsOneWidget);
    await tick(tester, 'Me');
    await tick(tester, 'Ali');
    expect(find.text(S.tickWhoShared), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, S.done))
          .onPressed,
      isNull,
    );
    await tick(tester, 'Ali');
    await tapText(tester, S.done);
    await scrollTo(tester, find.text(S.onlyOneShares('Ali', 'Jug')));
    expect(find.text(S.onlyOneShares('Ali', 'Jug')), findsOneWidget);
  });

  testWidgets('quick split: price, friends, save; friends offered next time', (
    tester,
  ) async {
    await pumpApp(tester);
    await openSplit(tester);
    await tapText(tester, S.quickSplit);
    expect(find.text(S.quickNeeds), findsOneWidget);
    await tester.enterText(field(S.quickPrice), '20');
    await settle(tester);
    // Only me so far: nobody owes anything, so it can't be saved.
    expect(find.text(S.quickNeeds), findsOneWidget);
    await addFriend(tester, 'Ali');
    await addFriend(tester, 'Siti');
    expect(
      find.text('RM20.00 ÷ 3 people = RM6.66 to RM6.67 each'),
      findsOneWidget,
    );
    expect(find.text('RM6.67'), findsNWidgets(2));
    expect(find.text('RM6.66'), findsOneWidget);
    await tapText(tester, S.saveBill);
    expect(find.text(S.billSaved), findsOneWidget);
    expect(find.text(S.quickItem), findsWidgets);
    expect(find.text(S.sendTo('Ali')), findsOneWidget);
    await letSnackBarGo(tester);
    await pressBack(tester);

    // Next time Ali is one tap, no typing.
    await openSplit(tester);
    await tapText(tester, S.quickSplit);
    await tester.enterText(field(S.quickPrice), '9');
    await settle(tester);
    await tick(tester, 'Ali');
    expect(find.text('RM9.00 ÷ 2 people = RM4.50 each'), findsOneWidget);
  });

  testWidgets('share sheet at 200% text, and Android rules', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester, textScale: 2, narrow: true);
    await openSplit(tester);
    await addFriend(tester, 'Ali');
    await addJug(tester);
    await openShareSheet(tester);
    await meetsAndroidRules(tester);
    await tapText(tester, S.done);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('quick split at 200% text, and Android rules', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester, textScale: 2, narrow: true);
    await openSplit(tester);
    await tapText(tester, S.quickSplit);
    await tester.enterText(field(S.quickPrice), '20');
    await addFriend(tester, 'Ali');
    await meetsAndroidRules(tester);
    await scrollTo(tester, find.text(S.saveBill));
    await meetsAndroidRules(tester);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });
}
