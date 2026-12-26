import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/app/strings.dart';

import '../helpers.dart';
import 'accessibility_test.dart' show meetsAndroidRules;

Future<void> tapItem(WidgetTester tester, String name, [int times = 1]) async {
  for (var i = 0; i < times; i++) {
    await tapText(tester, name);
  }
}

/// The gold button of the items page.
FilledButton mainButton(WidgetTester tester) => tester.widget<FilledButton>(
  find.byWidgetPredicate((w) => w is FilledButton).last,
);

/// The sample receipt, with everything tapped. Ends on the items page.
Future<void> splitSampleWithAli(WidgetTester tester) async {
  await openAdd(tester, S.addSplitBill);
  expect(find.text(S.splitStart), findsOneWidget);
  await tapText(tester, S.trySampleReceipt);
  expect(find.text(S.tapWhatYouHad), findsOneWidget);
  await scrollTo(tester, find.text('Nasi Lemak Ayam'));
  expect(find.text(S.itemsLeft(10)), findsOneWidget); // 3 + 2 + 2 + 2 + 1

  // Add Ali; Ali becomes the one tapping.
  await addFriend(tester, 'Ali');
  await scrollTo(tester, find.text(S.tapWhatHad('Ali')));
  await tapItem(tester, 'Nasi Lemak Ayam');
  await tapItem(tester, 'Ice Lemon Tea');

  // Now me, for everything else.
  await pickPerson(tester, 'Me');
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
    await scrollTo(tester, find.text('Me 2, Ali 1'));

    await tapText(tester, S.seeShares);
    expect(find.text(S.whoPaysWhat), findsOneWidget);
    // Every line of the working shows without a tap, and the total.
    // Ali: RM12.00 + RM10.00 + RM22.00 ÷ RM75.00 × RM12.00.
    expect(find.text('Nasi Lemak Ayam: 1 × RM12.00'), findsOneWidget);
    expect(
      find.text('Service charge + SST: RM22.00 ÷ RM75.00 food × RM12.00'),
      findsOneWidget,
    );
    expect(find.text(S.paysYou), findsOneWidget);
    expect(find.text('RM25.52'), findsNWidgets(2)); // Ali, and Ali's total
    await scrollTo(tester, find.text(S.youPaidTheBill));
    expect(find.text('RM61.48'), findsWidgets); // me, the payer
    await scrollTo(
      tester,
      find.text('Receipt total RM87.00 matches the bill.'),
    );
    // Both shares come out in whole sen, so there is no rounding to explain.
    expect(find.text(S.roundingNote), findsNothing);

    await tapText(tester, S.saveBill);
    expect(find.text(S.billSaved), findsOneWidget);
    expect(find.text(S.sendTo('Ali')), findsOneWidget);
    expect(
      find.text('0 of 1 paid back · RM25.52 still owed to you'),
      findsOneWidget,
    );
    expect(find.textContaining(S.youPaid), findsWidgets);

    // Friends owe you, on the Money tab.
    await tester.pageBack();
    await settle(tester);
    await tester.tap(find.text(S.tabMoney));
    await settle(tester);
    expect(find.text(S.friendsOweYou), findsOneWidget);
    expect(find.text('RM25.52'), findsOneWidget);

    // Mark Ali paid from the bill.
    await tapText(tester, S.friendsOweYou);
    expect(find.text('Wed 16 Dec · You paid · 2 people\n0/1 paid'), findsOne);
    await tapText(tester, 'Restoran Ali Maju');
    await tapText(tester, S.markPaid);
    expect(find.textContaining(S.allSettled), findsOneWidget);
  });

  testWidgets('a friend who paid: no "You paid", and you owe them', (
    tester,
  ) async {
    await pumpApp(tester);
    await typeFirstItem(tester, 'Nasi', '10');
    await tapItem(tester, 'Nasi');
    await addFriend(tester, 'Ali');
    await tapItem(tester, 'Nasi');
    await tapText(tester, S.seeShares);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Ali'));
    await settle(tester);
    expect(find.text(S.pays('Ali')), findsOneWidget);
    expect(find.text(S.paidTheBill), findsOneWidget);
    expect(find.text(S.youPaidTheBill), findsNothing);
    await tapText(tester, S.saveBill);
    expect(find.textContaining('Ali paid'), findsOneWidget);
    expect(find.textContaining('RM5.00 still owed to Ali'), findsOneWidget);
    expect(find.text(S.whatYouHad), findsOneWidget);
  });

  testWidgets('no shares until every item is tapped', (tester) async {
    await pumpApp(tester);
    await openAdd(tester, S.addSplitBill);
    await tapText(tester, S.trySampleReceipt);
    await tapItem(tester, 'Maggi Goreng');
    expect(find.text(S.itemsLeft(9)), findsOneWidget);
    expect(mainButton(tester).onPressed, isNull);
    expect(find.text(S.seeShares), findsNothing);
  });

  testWidgets('a second person on 1 item shares it; tap again to take off', (
    tester,
  ) async {
    await pumpApp(tester);
    await typeFirstItem(tester, 'Satay', '30');
    expect(find.text(S.nobodyYet), findsOneWidget);
    await tapItem(tester, 'Satay');
    expect(find.text('Me'), findsNWidgets(2)); // the chip and the item
    await addFriend(tester, 'Ali');
    await tapItem(tester, 'Satay');
    expect(find.text('Me, Ali · shared by 2'), findsOneWidget);
    await addFriend(tester, 'Siti');
    await tapItem(tester, 'Satay');
    await tapText(tester, S.seeShares);
    // RM30.00 ÷ 3 = RM10.00
    expect(find.text('Satay (RM30.00 shared ÷ 3)'), findsNWidgets(3));
    await tapText(tester, S.back);
    await tapItem(tester, 'Satay');
    expect(find.text('Me, Ali · shared by 2'), findsOneWidget);
  });

  testWidgets('Everyone shares an item in one tap', (tester) async {
    await pumpApp(tester);
    await typeFirstItem(tester, 'Jug', '20', qty: 2);
    expect(find.text(S.everyone), findsNothing); // only you so far
    await addFriend(tester, 'Ali');
    await pickPerson(tester, S.everyone);
    expect(find.text(S.tapWhatShared), findsOneWidget);
    await tapItem(tester, 'Jug');
    expect(find.text('Me, Ali · shared by 2'), findsOneWidget);
    await tapItem(tester, 'Jug');
    expect(find.text('Nobody yet · 2 left'), findsOneWidget);
  });

  testWidgets('no units left: the item says so, and one can be taken off', (
    tester,
  ) async {
    await pumpApp(tester);
    await typeFirstItem(tester, 'Teh', '3', qty: 2);
    await tapItem(tester, 'Teh', 3);
    expect(find.text(S.allTaken(2)), findsOneWidget);
    await tester.tap(find.byTooltip(S.untapOne));
    await settle(tester);
    expect(find.text('Me 1 · 1 left'), findsOneWidget);
  });

  testWidgets('a bill left half way is kept, and offered again', (
    tester,
  ) async {
    await pumpApp(tester);
    await tapTab(tester, S.tabMoney);
    await tapText(tester, S.splitTitle);
    await tapText(tester, S.splitNew);
    await tapText(tester, S.typeItems);
    await fillItem(tester, 'Nasi', '10');
    await tapItem(tester, 'Nasi');
    await tapText(tester, S.seeShares);

    // Back from the shares goes to the items, not out of the bill.
    await pressBack(tester);
    expect(find.text(S.tapWhatYouHad), findsOneWidget);
    expect(find.text(S.billKept), findsNothing);
    await pressBack(tester);
    expect(find.text(S.billKept), findsOneWidget);
    expect(find.text(S.splitNew), findsNothing);
    await tapText(tester, S.continueBill('Nasi'));
    expect(find.text('Nasi'), findsOneWidget);

    // Start over is in the menu.
    await tester.tap(find.byTooltip('Show menu'));
    await settle(tester);
    await tapText(tester, S.startOver);
    expect(find.text(S.splitStart), findsOneWidget);
    await letSnackBarGo(tester);
    await pressBack(tester);
    expect(find.text(S.billKept), findsNothing);
    expect(find.text(S.splitNew), findsOneWidget);
  });

  testWidgets('search shows once there are more than 5 bills', (tester) async {
    await pumpApp(tester);
    Future<void> save(String name) async {
      await typeFirstItem(tester, name, '10');
      await addFriend(tester, 'Ali');
      await tapItem(tester, name);
      await tapText(tester, S.seeShares);
      await tapText(tester, S.saveBill);
      await letSnackBarGo(tester);
      await pressBack(tester);
    }

    for (var i = 1; i <= 5; i++) {
      await save('Nasi $i');
    }
    await tapTab(tester, S.tabMoney);
    await tapText(tester, S.splitTitle);
    expect(find.text(S.yourBills), findsOneWidget);
    expect(find.text(S.searchBills), findsNothing);
    await pressBack(tester);
    await save('Nasi 6');
    await tapText(tester, S.splitTitle);
    expect(find.text(S.searchBills), findsOneWidget);
  });

  testWidgets('split bill at 200% text, and Android rules', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester, textScale: 2, narrow: true);
    await openAdd(tester, S.addSplitBill);
    await meetsAndroidRules(tester);
    await pressBack(tester);
    await splitSampleWithAli(tester);
    await meetsAndroidRules(tester);
    await tapText(tester, S.seeShares);
    await meetsAndroidRules(tester);
    await tapText(tester, S.saveBill);
    await meetsAndroidRules(tester);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });
}
