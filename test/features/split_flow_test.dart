import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/app/strings.dart';

import '../helpers.dart';

Future<void> tapItem(WidgetTester tester, String name, [int times = 1]) async {
  for (var i = 0; i < times; i++) {
    await tapText(tester, name);
  }
}

Future<void> splitSampleWithAli(WidgetTester tester) async {
  await tester.tap(find.text(S.tabAdd));
  await settle(tester);
  await tapText(tester, S.addSplitBill);
  expect(find.text(S.noItems), findsOneWidget);
  await tapText(tester, S.trySampleReceipt);
  await scrollTo(tester, find.text('Nasi Lemak Ayam'));
  expect(find.text('Nasi Lemak Ayam'), findsOneWidget);

  // Add Ali; Ali becomes the one tapping.
  await tapText(tester, S.addFriend);
  await tester.enterText(find.byType(TextField).last, 'Ali');
  await tapText(tester, S.save);
  await tapItem(tester, 'Nasi Lemak Ayam');
  await tapItem(tester, 'Ice Lemon Tea');

  // Now me, for everything else.
  await scrollTo(tester, find.widgetWithText(ChoiceChip, 'Me'));
  await tester.tap(find.widgetWithText(ChoiceChip, 'Me'));
  await settle(tester);
  await tapItem(tester, 'Nasi Lemak Ayam', 2);
  await tapItem(tester, 'Ice Lemon Tea');
  await tapItem(tester, 'Roti Canai', 2);
  await tapItem(tester, 'Teh Tarik', 2);
  await tapItem(tester, 'Maggi Goreng');
}

void main() {
  testWidgets('split the sample receipt, save, and see who owes', (
    tester,
  ) async {
    await pumpApp(tester);
    await splitSampleWithAli(tester);

    await scrollTo(tester, find.text(S.everythingTapped));
    expect(find.text(S.everythingTapped), findsOneWidget);
    expect(
      find.text('Receipt total RM87.45 matches the bill.'),
      findsOneWidget,
    );
    expect(find.text('RM25.66'), findsOneWidget); // Ali
    expect(find.text('RM61.79'), findsOneWidget); // me, the payer

    await tapText(tester, S.saveBill);
    expect(find.text(S.billSaved), findsOneWidget);
    expect(find.text(S.sendTo('Ali')), findsOneWidget);
    expect(
      find.text('0 of 1 paid back · RM25.66 still owed to Me'),
      findsOneWidget,
    );

    // Friends owe you, on the Money tab.
    await tester.pageBack();
    await settle(tester);
    await tester.tap(find.text(S.tabMoney));
    await settle(tester);
    expect(find.text(S.friendsOweYou), findsOneWidget);
    expect(find.text('RM25.66'), findsOneWidget);

    // Mark Ali paid from the bill.
    await tapText(tester, S.friendsOweYou);
    await tapText(tester, 'Restoran Ali Maju');
    await tapText(tester, S.markPaid);
    expect(find.textContaining(S.allSettled), findsOneWidget);
  });

  testWidgets('cannot save until every item is tapped', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text(S.tabAdd));
    await settle(tester);
    await tapText(tester, S.addSplitBill);
    await tapText(tester, S.trySampleReceipt);
    await tapItem(tester, 'Maggi Goreng');
    await scrollTo(tester, find.text(S.tapAllFirst));
    expect(find.text(S.tapAllFirst), findsOneWidget);
    expect(
      find.textContaining('Not tapped yet: Nasi Lemak Ayam ×3'),
      findsOneWidget,
    );
  });

  testWidgets('split bill at 200% text', (tester) async {
    await pumpApp(tester, textScale: 2);
    await splitSampleWithAli(tester);
    expect(tester.takeException(), isNull);
    await tapText(tester, S.saveBill);
    expect(tester.takeException(), isNull);
  });
}
