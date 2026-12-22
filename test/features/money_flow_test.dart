import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/app/strings.dart';
import 'package:share2_money/features/calendar/month_grid.dart';
import 'package:share2_money/features/money/sample_money.dart';
import 'package:share2_money/features/common/fields.dart';
import 'package:share2_money/features/common/photo_text.dart';
import 'package:share2_money/features/money/upload_screen.dart';
import 'package:share2_money/import/pdf_lines.dart';
import 'package:share2_money/money/categories.dart';
import 'package:share2_money/money/sen.dart';
import 'package:share2_money/money/spending.dart';

import '../helpers.dart';
import 'scan_flow_test.dart' show photoOf;

const csv =
    'Date,Description,Debit,Credit\n'
    '01/12/2026,GRAB RIDE,15.00,\n'
    '02/12/2026,SALARY DEC,,"3,000.00"\n'
    '04/12/2026,PETRONAS,60.50,\n';

Future<void> openMoney(WidgetTester tester) => tapTab(tester, S.tabMoney);

/// The sample's totals for December, worked out the same way as the app.
Totals sampleDecember() {
  final rows = sampleMoney(testNow);
  return totals(
    inMonth(
      [
        for (final r in rows)
          Tx(
            date: r.date,
            description: r.description,
            sen: r.sen,
            dir: r.dir,
            category: r.category,
          ),
      ],
      2026,
      12,
    ),
  );
}

void main() {
  testWidgets('sample statements fill Money, The numbers and the calendar', (
    tester,
  ) async {
    await pumpApp(tester);
    await openMoney(tester);
    expect(find.text(S.moneyEmptyTitle), findsOneWidget);

    await tapText(tester, S.trySampleMoney);
    await letSnackBarGo(tester);
    expect(find.text(S.sampleMoneyBanner), findsOneWidget);
    final t = sampleDecember();
    expect(find.text(S.spent), findsOneWidget);
    expect(find.text(rm(t.moneyOut)), findsOneWidget);

    // Last month has the salary, so the net shows too.
    await tester.tap(find.byTooltip(S.prevMonth));
    await settle(tester);
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.textContaining('Net RM'), findsOneWidget);

    await tapText(tester, S.moneyMore);
    await tapText(tester, S.whereItWent);
    await scrollTo(tester, find.text(S.theNumbers));
    await scrollTo(tester, find.text('Savings rate'));
    await scrollTo(tester, find.text('Over-limit days'));
    expect(find.text('Over-limit days'), findsOneWidget);
    expect(find.textContaining('Aim for'), findsNothing);
    expect(find.textContaining('could save'), findsNothing);
    await tester.pageBack();
    await settle(tester);

    // Money calendar.
    await tester.tap(find.text(S.tabCalendar));
    await settle(tester);
    await tester.tap(find.widgetWithText(ChoiceChip, S.calendarMoney));
    await settle(tester);
    await tapText(tester, S.colourMeaning);
    expect(find.textContaining('Daily limit'), findsOneWidget);
    expect(find.textContaining("Rent and bills don't count"), findsOneWidget);
    await pressBack(tester);
    // The first tap shows the day at the bottom, the next one opens it.
    await scrollToTop(tester);
    await tester.tap(find.bySemanticsLabel(RegExp(r'^Tue 15 Dec')));
    await settle(tester);
    expect(find.text(S.close), findsNothing);
    await tester.tap(find.byType(DayCard));
    await settle(tester);
    expect(find.text(S.close), findsOneWidget);
    await tapText(tester, S.close);

    // Clear the sample.
    await tapTab(tester, S.tabMoney);
    await tapText(tester, S.clearSampleMoney);
    expect(find.text(S.moneyEmptyTitle), findsOneWidget);
  });

  testWidgets('add spending: number keys, one tap, saved', (tester) async {
    await pumpApp(tester);
    await addSpending(tester, '12.5', Category.food);
    expect(
      find.text(S.savedAs(Category.food.label, 'RM12.50')),
      findsOneWidget,
    );
    await letSnackBarGo(tester);

    await openMoney(tester);
    expect(find.text('RM12.50'), findsOneWidget); // the month
    expect(find.text('−RM12.50'), findsOneWidget); // the row
    expect(find.text(Category.food.label), findsOneWidget);
    // Added from Money too: back on Money after it.
    await tester.tap(find.widgetWithText(FilledButton, S.addSpending));
    await settle(tester);
    await typeKeys(tester, '7.5');
    await tapText(tester, S.next);
    await tapText(tester, Category.transport.label);
    expect(find.text('RM20.00'), findsOneWidget);
  });

  testWidgets('Undo takes a spending back', (tester) async {
    await pumpApp(tester);
    await openMoney(tester);
    await addSpending(tester, '12.5', Category.food);
    expect(find.text('RM12.50'), findsOneWidget);
    await tapText(tester, S.undo);
    expect(find.text('RM12.50'), findsNothing);
    expect(find.text(S.moneyEmptyTitle), findsOneWidget);
  });

  testWidgets('a note, another day and money in', (tester) async {
    await pumpApp(tester);
    await openAdd(tester, S.addSpending);
    await typeKeys(tester, '50');
    await tapText(tester, S.next);
    expect(find.text(S.oneTapSaves('Wed 16 Dec')), findsOneWidget);
    await tapText(tester, S.addNote);
    await tester.enterText(find.byType(TextField), 'Nasi lemak');
    await tapText(tester, S.save);
    await tester.tap(find.widgetWithText(ActionChip, 'Wed 16 Dec'));
    await settle(tester);
    await tapText(tester, '3');
    await tapText(tester, 'OK');
    expect(find.text(S.oneTapSaves('Thu 3 Dec')), findsOneWidget);
    await tapText(tester, S.isMoneyIn);
    expect(find.text(S.incomeWhat('RM50.00')), findsOneWidget);
    // Money in is never food or rent.
    expect(find.text(Category.food.label), findsNothing);
    await tapText(tester, Category.income.label);
    await openMoney(tester);
    expect(find.text('+RM50.00'), findsOneWidget);
    expect(find.text('Nasi lemak'), findsOneWidget);
    expect(find.textContaining('3 Dec · '), findsOneWidget);
  });

  testWidgets('a double tap on Next does not pick a category', (tester) async {
    await pumpApp(tester);
    await openAdd(tester, S.addSpending);
    await typeKeys(tester, '5');
    final next = tester.getCenter(find.text(S.next));
    await tester.tapAt(next);
    await tester.pump(const Duration(milliseconds: 80));
    // Where a category is about to be: nothing happens yet.
    await tester.tapAt(tester.getCenter(find.text(Category.others.label)));
    await settle(tester);
    expect(find.text(S.spendWhat('RM5.00')), findsOneWidget);
  });

  testWidgets('fix a spending typed by hand: amount and category', (
    tester,
  ) async {
    await pumpApp(tester);
    await addSpending(tester, '12.5', Category.food);
    await letSnackBarGo(tester);
    await openMoney(tester);
    await tapText(tester, Category.food.label);
    await tester.tap(find.widgetWithText(ChangeRow, '−RM12.50'));
    await settle(tester);
    await typeKeys(tester, '21');
    await tapText(tester, S.next);
    await tester.tap(find.widgetWithText(ChoiceChip, Category.groceries.label));
    await settle(tester);
    await tapText(tester, S.save);
    expect(find.text('−RM21.00'), findsOneWidget);
    expect(find.text(Category.groceries.label), findsOneWidget);
  });

  testWidgets('phone Back on another tab goes to Stall first', (tester) async {
    await pumpApp(tester);
    for (final tab in [S.tabMoney, S.tabCalendar, S.tabMe]) {
      await tapTab(tester, tab);
      expect(find.text(S.setUpStall), findsNothing);
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.text(S.setUpStall), findsOneWidget);
    }
  });

  testWidgets('upload a CSV, review, add; the same file again is unticked', (
    tester,
  ) async {
    await pumpApp(
      tester,
      overrides: [
        statementPickerProvider.overrideWithValue(
          () async =>
              (name: 'dec.csv', bytes: Uint8List.fromList(utf8.encode(csv))),
        ),
      ],
    );
    await openMoney(tester);
    await tapText(tester, S.uploadTitle);
    await tapText(tester, S.chooseStatement);
    expect(find.text(S.foundRows(3)), findsOneWidget);
    expect(find.text('Maybank · in RM3,000.00 · out RM75.50'), findsOneWidget);
    await tapText(tester, S.addRows(3));
    expect(find.text(S.addedRows(3)), findsOneWidget);
    await letSnackBarGo(tester);
    // 3000.00 − 15.00 − 60.50
    expect(
      find.text('Net RM2,924.50 = in RM3,000.00 − out RM75.50'),
      findsOneWidget,
    );

    await tapText(tester, S.moneyMore);
    await tapText(tester, S.uploadTitle);
    expect(find.text(S.yourStatements), findsOneWidget);
    await tapText(tester, S.chooseStatement);
    expect(find.textContaining(S.alreadyAdded(3)), findsOneWidget);
    final add = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text(S.addRows(0)),
        matching: find.byWidgetPredicate((w) => w is FilledButton),
      ),
    );
    expect(add.onPressed, isNull);
  });

  testWidgets('a locked PDF asks for its password', (tester) async {
    Future<List<String>> reader(Uint8List b, {String? password}) async {
      if (password != 'S3cret') throw const PdfLockedException();
      return ['Statement 2026', '03/12/26 SALE DEBIT 12.50- 4,437.50'];
    }

    await pumpApp(
      tester,
      overrides: [
        statementPickerProvider.overrideWithValue(
          () async => (name: 'dec.pdf', bytes: Uint8List(4)),
        ),
        pdfReaderProvider.overrideWithValue(reader),
      ],
    );
    await openMoney(tester);
    await tapText(tester, S.uploadTitle);
    await tapText(tester, S.chooseStatement);
    expect(find.text(S.pdfLocked), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, S.password), 'nope');
    await tapText(tester, S.unlock);
    expect(find.text(S.pdfWrongPassword), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, S.password),
      'S3cret',
    );
    await tapText(tester, S.unlock);
    expect(find.text(S.foundRows(1)), findsOneWidget);
    expect(find.text('SALE DEBIT'), findsOneWidget);
  });

  testWidgets('change a category and leave a row out of totals', (
    tester,
  ) async {
    await pumpApp(tester);
    await openMoney(tester);
    await tapText(tester, S.trySampleMoney);
    await letSnackBarGo(tester);
    await tapText(tester, S.seeAll);
    expect(find.text(S.allTransactions), findsWidgets);

    await tester.enterText(find.byType(TextField), 'petronas');
    await settle(tester);
    await tester.tap(find.text('PETRONAS SETIA ALAM').first);
    await settle(tester);
    await tapText(tester, S.leaveOut);
    await tapText(tester, S.save);
    expect(find.textContaining(S.leftOut), findsOneWidget);
    expect(find.textContaining(Category.transport.label), findsWidgets);
  });

  testWidgets('own daily limit shows in the calendar working', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text(S.tabMe));
    await settle(tester);
    await tapText(tester, S.moneySettings);
    await tester.enterText(field(S.ownLimit), '30');
    await tapText(tester, S.save);

    await tester.tap(find.text(S.tabCalendar));
    await settle(tester);
    await tester.tap(find.widgetWithText(ChoiceChip, S.calendarMoney));
    await settle(tester);
    await tapText(tester, S.colourMeaning);
    expect(
      find.textContaining('Daily limit RM30.00 = your own daily limit.'),
      findsOneWidget,
    );
  });

  testWidgets('Money at 200% text', (tester) async {
    await pumpApp(tester, textScale: 2);
    await openMoney(tester);
    await tapText(tester, S.trySampleMoney);
    await letSnackBarGo(tester);
    await tapText(tester, S.moneyMore);
    await tapText(tester, S.whereItWent);
    await scrollTo(tester, find.text(S.theNumbers));
    await tester.pageBack();
    await settle(tester);
    await tapText(tester, S.seeAll);
    await tester.pageBack();
    await settle(tester);
    await tester.tap(find.text(S.tabCalendar));
    await settle(tester);
    await tester.tap(find.widgetWithText(ChoiceChip, S.calendarMoney));
    await settle(tester);
    await tapText(tester, S.colourMeaning);
    await tapText(tester, S.change);
    expect(find.text(S.ownLimit), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('RM0.00 spending is refused', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text(S.tabAdd));
    await settle(tester);
    await tapText(tester, S.addSpending);
    await typeKeys(tester, '0');
    await tapText(tester, S.next);
    expect(find.text(S.moreThanZero), findsOneWidget);
    await tapText(tester, S.next);
    expect(find.text(S.spendAsk), findsOneWidget); // still here
  });

  testWidgets('a newest-first statement shows its newest month', (
    tester,
  ) async {
    const newestFirst =
        'Date,Description,Amount\n'
        '15/12/2026,Tealive,-9.90\n'
        '30/11/2026,Lotus,-45.00\n'
        '28/10/2026,Shopee,-20.00\n';
    await pumpApp(
      tester,
      overrides: [
        statementPickerProvider.overrideWithValue(
          () async => (
            name: 'maybank.csv',
            bytes: Uint8List.fromList(utf8.encode(newestFirst)),
          ),
        ),
      ],
    );
    await openMoney(tester);
    await tapText(tester, S.uploadTitle);
    await tapText(tester, S.chooseStatement);
    await tapText(tester, S.addRows(3));
    await letSnackBarGo(tester);
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('Tealive'), findsOneWidget);
  });

  testWidgets('a photo of a statement goes to the same review list', (
    tester,
  ) async {
    final asked = <PhotoFrom>[];
    var lines = photoOf(const [
      ('CIMB Bank Statement 2026', null),
      ('6 Nov 2026 SHOPEE PAY', 'RM 35.90 DR 464.10'),
      ('7 Nov TNG RELOAD FROM CARD', '50.00 CR 514.10'),
    ]);
    final db = await pumpApp(
      tester,
      overrides: [
        photoPickerProvider.overrideWithValue((from) async {
          asked.add(from);
          return 'statement.jpg';
        }),
        textReaderProvider.overrideWithValue((path) async => lines),
      ],
    );
    await openMoney(tester);
    await tapText(tester, S.uploadTitle);
    await tapText(tester, S.statementPhoto);
    await tapText(tester, S.fromGallery);
    expect(asked, [PhotoFrom.gallery]);
    expect(find.text(S.foundRows(2)), findsOneWidget);
    expect(find.text('SHOPEE PAY'), findsOneWidget);
    await tapText(tester, S.addRows(2));

    final rows = await tester.runAsync(() => db.select(db.transactions).get());
    expect(
      [for (final r in rows!) (r.sen, r.source)],
      [(3590, 'photo'), (5000, 'photo')],
    );

    // A photo with no rows says so.
    lines = photoOf(const [('A cat', null)]);
    await letSnackBarGo(tester);
    await tapText(tester, S.moneyMore);
    await tapText(tester, S.uploadTitle);
    await tapText(tester, S.statementPhoto);
    await tapText(tester, S.takePhoto);
    expect(asked.last, PhotoFrom.camera);
    expect(find.text(S.noRowsInPhoto), findsOneWidget);
    // Statements from photos can be removed like the others.
    await scrollTo(tester, find.text(S.yourStatements));
    expect(find.text(S.yourStatements), findsOneWidget);
  });
}
