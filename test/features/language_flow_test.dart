import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/app/strings.dart';
import 'package:share2_money/data/database.dart';
import 'package:share2_money/data/lock_repo.dart';
import 'package:share2_money/data/money_repo.dart';
import 'package:share2_money/data/stall_repo.dart';
import 'package:share2_money/features/money/sample_money.dart';
import 'package:share2_money/features/stall/sample_stall.dart';
import 'package:share2_money/features/split/bill_draft.dart';
import 'package:share2_money/main.dart';

import '../helpers.dart';
import 'accessibility_test.dart' show meetsAndroidRules;

/// Me → Language → [to].
Future<void> pickLanguage(WidgetTester tester, Language to) async {
  await tapTab(tester, S.tabMe);
  await tapText(tester, S.languageTitle);
  await tapText(tester, to.ownName);
  expect(language, to);
}

/// Every word on the screen now.
Set<String> wordsShown(WidgetTester tester) => {
  for (final e in find.byType(RichText).evaluate())
    (e.widget as RichText).text.toPlainText(),
};

/// English words that would mean a line was missed. Names (stalls, banks,
/// shops) and the list of languages stay as they are.
final _english = RegExp(
  r'\b(the|your|you|and|or|is|are|of|for|to|from|with|this|night|nights|'
  r'costs?|sales|profit|loss|cash|money|save|add|delete|payments?|'
  r'statement|backup|total|shared?|paid|month|day|days|food|spent|'
  r'Sun|Mon|Tue|Wed|Thu|Fri|Sat|December)\b',
);

/// Made-up bank text in the sample, kept as a bank would print it.
final _fromTheBank = RegExp(
  'Transfer from Aiman|DuitNow QR payment received|Reload from Maybank',
);

void expectNoEnglish(WidgetTester tester, String where) {
  final left = wordsShown(tester).where(
    (t) =>
        _english.hasMatch(t.replaceAll(_fromTheBank, '')) &&
        t != Language.values.map((l) => l.ownName).join(' · '),
  );
  expect(left, isEmpty, reason: where);
  expect(tester.takeException(), isNull, reason: where);
}

Future<void> seedAll(StallRepo repo) async {
  await loadSampleStall(repo, testNow);
  await MoneyRepo(repo.db).loadSample(sampleMoney(testNow), testNow);
}

/// Opens the main screens one by one and runs [check] on each, from top to
/// bottom.
Future<void> tour(
  WidgetTester tester,
  Future<void> Function(String where) check,
) async {
  Future<void> look(String where) async {
    await check(where);
    final list = find.byType(Scrollable).hitTestable();
    if (list.evaluate().isEmpty) return;
    for (var i = 0; i < 3; i++) {
      await tester.drag(list.first, const Offset(0, -500));
      await tester.pumpAndSettle();
      await check('$where, scrolled');
    }
  }

  Future<void> visit(String text) async {
    await tapText(tester, text);
    await look(text);
    await pressBack(tester);
  }

  await tapTab(tester, S.tabStall);
  await look('Stall');
  await tapText(tester, S.stallMore);
  await look('Stall, more');
  await visit(S.report);
  await visit(S.paymentsToCheck(1));
  await tapText(tester, S.stallMore);
  await visit(S.tngTitle);
  await tapTab(tester, S.tabMoney);
  await look('Money');
  await visit(S.seeAll);
  await tapText(tester, S.moneyMore);
  await look('Money, more');
  await visit(S.whereItWent);
  await tapText(tester, S.moneyMore);
  await visit(S.uploadTitle);
  await tapTab(tester, S.tabCalendar);
  await look('Calendar');
  await visit(S.fullBreakdown);
  await scrollToTop(tester);
  await tester.tap(find.widgetWithText(ChoiceChip, S.calendarMoney));
  await settle(tester);
  await look('Money calendar');
  await visit(S.colourMeaning);
  await tapTab(tester, S.tabMe);
  await look('Me');
  for (final t in [
    S.editStall,
    S.myQrTitle,
    S.moneySettings,
    S.backupTitle,
    S.appLock,
    S.yourData,
  ]) {
    await visit(t);
  }
  await tapTab(tester, S.tabAdd);
  await look('+');
  await tapText(tester, S.addRead);
  await look('+, read');
  await pressBack(tester);
  await openAdd(tester, S.addSpending);
  await look('Add spending');
  await typeKeys(tester, '20');
  await tapText(tester, S.next);
  await look('Add spending, what for');
  await tapText(tester, S.isMoneyIn);
  await look('Add spending, money in');
  await pressBack(tester);
  await pressBack(tester);
  await openAdd(tester, S.addSplitBill);
  await look('Split bill, start');
  await tapText(tester, S.quickSplit);
  await look('Quick split, price');
  await typeKeys(tester, '20');
  await tapText(tester, S.next);
  await look('Quick split, nobody');
  await addFriend(tester, 'Ali');
  await look('Quick split');
  await pressBack(tester);
  await pressBack(tester);
  await tapTab(tester, S.tabAdd);
  await tapText(tester, S.addSplitBill);
  await tapText(tester, S.trySampleReceipt);
  await look('Split bill');
  await scrollTo(tester, find.byTooltip(S.editItem));
  await tester.tap(find.byTooltip(S.editItem).last);
  await settle(tester);
  await look('Item');
  await tapText(tester, S.shareItem);
  await look('Who shared');
  await tapText(tester, S.done);
  await addFriend(tester, 'Ali');
  await pickPerson(tester, S.everyone);
  for (final (name, _, _) in sampleItems) {
    await tapText(tester, name);
  }
  await look('Split bill, everyone');
  await tapText(tester, S.seeShares);
  await look('Shares');
  await tapText(tester, S.saveBill);
  await look('Bill');
  await letSnackBarGo(tester);
  await pressBack(tester);
  await tapTab(tester, S.tabMoney);
  await visit(S.splitTitle);
}

void main() {
  tearDown(() => language = Language.english);

  testWidgets('starts in English; Me changes every open screen at once', (
    tester,
  ) async {
    await pumpApp(tester, seed: seedAll);
    expect(find.text('Ready to sell tonight?'), findsOneWidget);
    // Open every tab first, so they are all already built in English.
    await tapTab(tester, 'Money');
    await tapTab(tester, 'Calendar');
    await tapTab(tester, 'Me');
    expect(find.text('English · Bahasa Melayu · 中文'), findsOneWidget);

    await pickLanguage(tester, Language.malay);
    for (final t in ['Gerai', 'Duit', 'Kalendar', 'Saya']) {
      await tapTab(tester, t);
      expectNoEnglish(tester, t);
    }
    await pickLanguage(tester, Language.chinese);
    for (final t in ['摊位', '钱', '日历', '我']) {
      await tapTab(tester, t);
      expectNoEnglish(tester, t);
    }
    await pickLanguage(tester, Language.english);
    expect(find.text('Stall details'), findsOneWidget);
    await tapTab(tester, 'Stall');
    expect(find.text('Ready to sell tonight?'), findsOneWidget);
  });

  testWidgets('the choice is kept when the app is opened again', (
    tester,
  ) async {
    final db = await pumpApp(tester);
    await pickLanguage(tester, Language.chinese);
    await tester.pumpWidget(const SizedBox());
    language = Language.english;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(() => testNow),
        ],
        child: const Share2App(),
      ),
    );
    await settle(tester);
    expect(find.text('每晚是赚还是亏'), findsOneWidget);
    expect(find.text('Profit or loss every night'), findsNothing);
  });

  testWidgets('something half typed is not lost', (tester) async {
    await pumpApp(tester);
    await tapText(tester, S.setUpStall);
    await tester.enterText(field(S.stallNameLabel), 'Kuih Mak Long');
    await tapTab(tester, S.tabMe);
    await pickLanguage(tester, Language.malay);
    await tapTab(tester, S.tabStall);
    expect(find.text('Kuih Mak Long'), findsOneWidget);
    expect(find.text('Nama gerai'), findsOneWidget);
  });

  testWidgets("Flutter's own words change too: the date picker", (
    tester,
  ) async {
    await pumpApp(tester);
    await pickLanguage(tester, Language.chinese);
    await tapTab(tester, S.tabAdd);
    await tapText(tester, S.addSpending);
    await typeKeys(tester, '5');
    await tapText(tester, S.next);
    await scrollTo(tester, find.byIcon(Icons.event));
    await tester.tap(find.byIcon(Icons.event));
    await settle(tester);
    expect(find.byType(DatePickerDialog), findsOneWidget);
    expect(find.text('取消'), findsOneWidget);
  });

  for (final l in [Language.malay, Language.chinese]) {
    testWidgets('${l.name}: no English on any main screen', (tester) async {
      await pumpApp(
        tester,
        seed: (repo) async {
          language = l; // the sample is loaded with the app in this language
          await seedAll(repo);
          await LockRepo(repo.db).setLanguage(l);
        },
      );
      await tour(tester, (where) async => expectNoEnglish(tester, where));
    });

    testWidgets('${l.name}: fits at 200% text on a small phone', (
      tester,
    ) async {
      await pumpApp(
        tester,
        textScale: 2,
        narrow: true,
        seed: (repo) async {
          await seedAll(repo);
          await LockRepo(repo.db).setLanguage(l);
        },
      );
      await tour(
        tester,
        (where) async => expect(tester.takeException(), isNull, reason: where),
      );
    });

    testWidgets('${l.name}: the main screens follow accessibility rules', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(
        tester,
        seed: (repo) async {
          await seedAll(repo);
          await LockRepo(repo.db).setLanguage(l);
        },
      );
      await meetsAndroidRules(tester);
      for (final t in [S.tabMoney, S.tabCalendar, S.tabMe]) {
        await tapTab(tester, t);
        await meetsAndroidRules(tester);
      }
      await tapText(tester, S.languageTitle);
      await meetsAndroidRules(tester);
      semantics.dispose();
    });
  }
}
