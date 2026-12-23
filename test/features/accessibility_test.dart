import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/app/strings.dart';
import 'package:share2_money/data/lock_repo.dart';
import 'package:share2_money/data/money_repo.dart';
import 'package:share2_money/features/money/sample_money.dart';
import 'package:share2_money/features/stall/sample_stall.dart';

import '../helpers.dart';

/// Android's own rules: tap targets at least 48dp, every button has a
/// name for screen readers, and text is easy to read on its background.
Future<void> meetsAndroidRules(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

void main() {
  testWidgets('the main screens follow Android\'s accessibility rules', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(
      tester,
      seed: (repo) async {
        await loadSampleStall(repo, testNow);
        await MoneyRepo(repo.db).loadSample(sampleMoney(testNow), testNow);
      },
    );

    // Stall
    await meetsAndroidRules(tester);
    await tapText(tester, S.paymentsToCheck(1));
    await meetsAndroidRules(tester);
    await pressBack(tester);

    // + and Add spending
    await tapTab(tester, S.tabAdd);
    await meetsAndroidRules(tester);
    await tapText(tester, S.addSpending);
    await typeKeys(tester, '5');
    await meetsAndroidRules(tester);
    await tapText(tester, S.next);
    await meetsAndroidRules(tester);
    await pressBack(tester);
    await pressBack(tester);

    // Money
    await tapTab(tester, S.tabMoney);
    await meetsAndroidRules(tester);
    await tapText(tester, S.moneyMore);
    await meetsAndroidRules(tester);
    await tapText(tester, S.whereItWent);
    await meetsAndroidRules(tester);
    await pressBack(tester);

    // Calendar
    await tapTab(tester, S.tabCalendar);
    await meetsAndroidRules(tester);
    await tester.tap(find.widgetWithText(ChoiceChip, S.calendarMoney));
    await settle(tester);
    await meetsAndroidRules(tester);

    // Me
    await tapTab(tester, S.tabMe);
    await meetsAndroidRules(tester);
    await tapText(tester, S.backupTitle);
    await meetsAndroidRules(tester);
    await pressBack(tester);
    await tapText(tester, S.appLock);
    await meetsAndroidRules(tester);
    await pressBack(tester);

    // Split bill with the sample receipt
    await tester.tap(find.text(S.tabAdd));
    await settle(tester);
    await tapText(tester, S.addSplitBill);
    await tapText(tester, S.trySampleReceipt);
    await meetsAndroidRules(tester);
    semantics.dispose();
  });

  testWidgets('every day of the calendar is big enough on a 360dp phone', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(
      tester,
      narrow: true,
      seed: (repo) => loadSampleStall(repo, testNow),
    );
    await tapTab(tester, S.tabCalendar);
    await meetsAndroidRules(tester);
    semantics.dispose();
  });

  testWidgets('dark theme: the same rules', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(
      tester,
      seed: (repo) async {
        await loadSampleStall(repo, testNow);
        await MoneyRepo(repo.db).loadSample(sampleMoney(testNow), testNow);
        await LockRepo(repo.db).setTheme(AppTheme.dark);
      },
    );
    expect(
      Theme.of(tester.element(find.byType(NavigationBar))).brightness,
      Brightness.dark,
    );
    await meetsAndroidRules(tester);
    await tapTab(tester, S.tabMoney);
    await meetsAndroidRules(tester);
    await tapTab(tester, S.tabCalendar);
    await meetsAndroidRules(tester);
    await tapTab(tester, S.tabMe);
    await meetsAndroidRules(tester);
    await tester.tap(find.text(S.tabAdd));
    await settle(tester);
    await tapText(tester, S.addSplitBill);
    await tapText(tester, S.trySampleReceipt);
    await meetsAndroidRules(tester);
    semantics.dispose();
  });
}
