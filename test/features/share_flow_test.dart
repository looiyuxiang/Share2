import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/app/strings.dart';

import '../helpers.dart';
import 'accessibility_test.dart' show meetsAndroidRules;

Future<void> tick(WidgetTester tester, String name) async {
  final chip = find.widgetWithText(FilterChip, name);
  await tester.ensureVisible(chip);
  await tester.tap(chip);
  await settle(tester);
}

/// Opens the sharing sheet of the bill's only item.
Future<void> openShareSheet(WidgetTester tester, [String? button]) async {
  await scrollTo(tester, find.byTooltip(S.editItem));
  await tester.tap(find.byTooltip(S.editItem));
  await settle(tester);
  await tapText(tester, button ?? S.shareItem);
}

void main() {
  testWidgets('share a jug on a bill: untick who did not drink', (
    tester,
  ) async {
    await pumpApp(tester);
    await typeFirstItem(tester, 'Jug', '20');
    for (final n in ['Ali', 'Siti', 'Abu']) {
      await addFriend(tester, n);
    }

    await openShareSheet(tester);
    expect(find.text('RM20.00 ÷ 4 people = RM5.00 each'), findsOneWidget);
    await tick(tester, 'Abu');
    expect(
      find.text('RM20.00 ÷ 3 people = RM6.66 to RM6.67 each'),
      findsOneWidget,
    );
    await tapText(tester, S.done);

    expect(find.text('Me, Ali, Siti · shared by 3'), findsOneWidget);
    await tapText(tester, S.seeShares);
    expect(find.text('RM6.67'), findsNWidgets(4)); // amount and working, × 2
    expect(find.text('RM6.66'), findsNWidgets(2));
    await tapText(tester, S.back);

    // Opening it again keeps who was ticked.
    await openShareSheet(tester, S.changeSharers);
    final abu = tester.widget<FilterChip>(
      find.widgetWithText(FilterChip, 'Abu'),
    );
    expect(abu.selected, isFalse);
  });

  testWidgets('one person on a shared jug is pointed out; nobody is refused', (
    tester,
  ) async {
    await pumpApp(tester);
    await typeFirstItem(tester, 'Jug', '20');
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
    await tapText(tester, S.seeShares);
    expect(find.text(S.onlyOneShares('Ali', 'Jug')), findsOneWidget);
  });

  testWidgets('quick split: price, friends, save; friends offered next time', (
    tester,
  ) async {
    await pumpApp(tester);
    await openAdd(tester, S.addSplitBill);
    await tapText(tester, S.quickSplit);
    await typeKeys(tester, '20');
    await tapText(tester, S.next);
    // Only me so far: nobody owes anything, so it can't be saved.
    expect(find.text('RM20.00 · ${S.quickNeeds}'), findsOneWidget);
    await addFriend(tester, 'Ali');
    await addFriend(tester, 'Siti');
    expect(
      find.text('RM20.00 ÷ 3 people = RM6.66 to RM6.67 each'),
      findsOneWidget,
    );
    expect(find.text('RM6.67'), findsNWidgets(4)); // amount and working, × 2
    await scrollTo(tester, find.text(S.roundingNote));
    expect(find.text('RM6.66'), findsNWidgets(2));
    await tapText(tester, S.saveBill);
    expect(find.text(S.billSaved), findsOneWidget);
    expect(find.text(S.quickItem), findsWidgets);
    expect(find.text(S.sendTo('Ali')), findsOneWidget);
    await letSnackBarGo(tester);
    await pressBack(tester);

    // Next time Ali is one tap, no typing.
    await openAdd(tester, S.addSplitBill);
    await tapText(tester, S.quickSplit);
    await typeKeys(tester, '9');
    await tapText(tester, S.next);
    await tick(tester, 'Ali');
    expect(find.text('RM9.00 ÷ 2 people = RM4.50 each'), findsOneWidget);
  });

  testWidgets('quick split: RM0.00 is refused, Back goes to the price', (
    tester,
  ) async {
    await pumpApp(tester);
    await openAdd(tester, S.addSplitBill);
    await tapText(tester, S.quickSplit);
    await typeKeys(tester, '0');
    await tapText(tester, S.next);
    expect(find.text(S.moreThanZero), findsOneWidget);
    await typeKeys(tester, '8');
    await tapText(tester, S.next);
    expect(find.text(S.whoSharedIt), findsOneWidget);
    await pressBack(tester);
    expect(find.text('RM 8'), findsOneWidget); // kept
  });

  testWidgets('share sheet at 200% text, and Android rules', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester, textScale: 2, narrow: true);
    await typeFirstItem(tester, 'Jug', '20');
    await addFriend(tester, 'Ali');
    await openShareSheet(tester);
    await meetsAndroidRules(tester);
    await tapText(tester, S.done);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('quick split at 200% text, and Android rules', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester, textScale: 2, narrow: true);
    await openAdd(tester, S.addSplitBill);
    await tapText(tester, S.quickSplit);
    await typeKeys(tester, '20');
    await meetsAndroidRules(tester);
    await tapText(tester, S.next);
    await addFriend(tester, 'Ali');
    await meetsAndroidRules(tester);
    await scrollTo(tester, find.text(S.saveBill));
    await meetsAndroidRules(tester);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });
}
