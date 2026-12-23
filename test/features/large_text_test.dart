import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/app/strings.dart';
import 'package:share2_money/data/lock_repo.dart';
import 'package:share2_money/features/money/upload_screen.dart';
import 'package:share2_money/features/stall/sample_stall.dart';
import 'package:share2_money/money/categories.dart';

import '../helpers.dart';
import 'lock_backup_flow_test.dart' show enterPin, openMe;
import 'split_flow_test.dart' show splitSampleWithAli;

/// Every screen at 200% text on a 360dp phone. Any overflow fails the test.
void main() {
  testWidgets('stall: setup, start, pack up and the night at 200%', (
    tester,
  ) async {
    await pumpApp(tester, textScale: 2, narrow: true);
    await tapText(tester, S.setUpStall);
    await tester.enterText(field(S.stallNameLabel), 'Matcha Kita');
    await scrollTo(tester, field(S.placeName));
    await tester.enterText(field(S.placeName), 'Pasar Malam Taman Melati');
    await scrollTo(tester, field(S.stallFee));
    await tester.enterText(field(S.stallFee), '15');
    await settle(tester);
    await tapText(tester, S.save);

    final place = find.byIcon(Icons.place_outlined);
    await scrollTo(tester, place);
    await tester.tap(place);
    await settle(tester);
    await tapText(tester, S.noPlace);
    await scrollTo(tester, place);
    await tester.tap(place);
    await settle(tester);
    await tapText(tester, 'Pasar Malam Taman Melati');
    await startFirstNight(tester);
    await openMore(tester, S.boughtStock);
    await pressBack(tester);

    await packUpWith(tester, cash: '1320.50');
    expect(find.text('RM1,255.50'), findsWidgets);
    await tapText(tester, S.addDetails);
    await tester.enterText(field(S.soldLabel), '140');
    await settle(tester);
    await tapText(tester, S.save);
    await tapText(tester, S.done);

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

    await tapText(tester, S.seeShares);
    await scrollTo(tester, find.text(S.billTitleLabel));
    await tapText(tester, S.saveBill);
    await letSnackBarGo(tester);
    await pressBack(tester);
    await tapTab(tester, S.tabMoney);
    await tapText(tester, S.splitTitle);
    await tapText(tester, 'Restoran Ali Maju');
    await tapText(tester, S.whatTheyHad('Ali'));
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
    await typeKeys(tester, '1234.5');
    await tapText(tester, S.next);
    await scrollTo(tester, find.text(Category.others.label));
    await pressBack(tester);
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

  testWidgets('lock, backup and QR payments at 200%', (tester) async {
    await pumpApp(
      tester,
      textScale: 2,
      narrow: true,
      seed: (repo) async {
        await loadSampleStall(repo, testNow);
        await LockRepo(repo.db).setPin('2468');
      },
    );
    // The PIN pad
    expect(find.text(S.enterPin), findsOneWidget);
    await tapText(tester, S.forgotPinTitle);
    await enterPin(tester, '2468');

    // QR payments and adding one
    await tapText(tester, S.paymentsToCheck(1));
    await scrollTo(tester, find.text(S.addQr));
    await tapText(tester, S.addQr);
    await scrollTo(tester, find.text(S.save));
    await pressBack(tester);
    await pressBack(tester);

    // Me: app lock and backup
    await openMe(tester, S.appLock);
    await tapText(tester, S.changePin);
    expect(find.text(S.enterOldPin), findsOneWidget);
    await pressBack(tester);
    await pressBack(tester);
    await tapText(tester, S.backupTitle);
    await tapText(tester, S.exportCsv);
    await scrollTo(tester, find.text(S.exportNights));
    expect(tester.takeException(), isNull);
  });
}
