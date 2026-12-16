import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/app/strings.dart';
import 'package:share2_money/features/money/upload_screen.dart';

import '../helpers.dart';
import 'split_flow_test.dart' show splitSampleWithAli;

/// Every screen at 200% text on a 360dp phone. Any overflow fails the test.
void main() {
  testWidgets('stall: setup, start, pack up and the night at 200%', (
    tester,
  ) async {
    await pumpApp(tester, textScale: 2, narrow: true);
    await tapText(tester, S.setUpStall);
    await tester.enterText(field(S.stallNameLabel), 'Matcha Kita');
    await tester.enterText(field(S.placeName), 'Pasar Malam Taman Melati');
    await tester.enterText(field(S.stallFee), '15');
    await settle(tester);
    await tapText(tester, S.save);

    await tapText(tester, S.startSelling);
    await tester.enterText(field(S.floatStart), '50');
    await settle(tester);
    await tapText(tester, S.startSelling);
    await letSnackBarGo(tester);

    await tapText(tester, S.packUp);
    await tester.enterText(field(S.floatEnd), '1320.50');
    await tester.enterText(field(S.soldLabel), '140');
    await settle(tester);
    await tapText(tester, S.packUp);
    expect(find.text('Untung RM1,255.50'), findsWidgets);

    await tapText(tester, S.tapForWorking);
    await scrollTo(tester, find.text(S.notSelling));
    expect(tester.takeException(), isNull);
  });

  testWidgets('split bill: charges, item form and history at 200%', (
    tester,
  ) async {
    await pumpApp(tester, textScale: 2, narrow: true);
    await splitSampleWithAli(tester);

    await tapText(tester, S.chargesTitle);
    await scrollTo(tester, find.text(S.chargesRates));
    expect(find.text(S.chargesAmounts), findsOneWidget);
    await tapText(tester, S.chargesRates);

    await tapText(tester, S.addItem);
    expect(find.text(S.itemPrice), findsOneWidget);
    await pressBack(tester); // close the item form

    await tapText(tester, S.saveBill);
    await letSnackBarGo(tester);
    await pressBack(tester);
    await tapTab(tester, S.tabMoney);
    await tapText(tester, S.splitTitle);
    expect(find.text(S.filterOwed), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('money: add by hand and the upload review at 200%', (
    tester,
  ) async {
    const csv =
        'Date,Description,Debit,Credit\n'
        '01/12/2026,RESTORAN ALI MAJU (MAMAK) TAMAN MELATI,1234.50,\n'
        '02/12/2026,SALARY DEC,,"3,000.00"\n';
    await pumpApp(
      tester,
      textScale: 2,
      narrow: true,
      overrides: [
        statementPickerProvider.overrideWithValue(
          () async =>
              (name: 'dec.csv', bytes: Uint8List.fromList(utf8.encode(csv))),
        ),
      ],
    );
    await tester.tap(find.text(S.tabAdd));
    await settle(tester);
    await tapText(tester, S.addSpending);
    expect(find.text(S.addByHand), findsOneWidget);
    await scrollTo(tester, find.byType(ChoiceChip).first);
    await pressBack(tester);

    await tapTab(tester, S.tabMoney);
    await tapText(tester, S.uploadTitle);
    await tapText(tester, S.chooseStatement);
    expect(find.text(S.foundRows(2)), findsOneWidget);
    expect(find.text('−RM1,234.50'), findsOneWidget);
    await tapText(tester, S.addRows(2));
    await letSnackBarGo(tester);
    await tapText(tester, S.seeAll);
    expect(tester.takeException(), isNull);
  });
}
