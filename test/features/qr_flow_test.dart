import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/app/strings.dart';
import 'package:share2_money/features/money/upload_screen.dart';
import 'package:share2_money/features/stall/sample_stall.dart';

import '../helpers.dart';

void main() {
  testWidgets('check a QR payment: business, then all checked', (tester) async {
    await pumpApp(tester, seed: (repo) => loadSampleStall(repo, testNow));
    await tapText(tester, S.paymentsToCheck(1));
    expect(find.text(S.qrHow), findsOneWidget);
    expect(find.text('${S.qrToCheck} (1)'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, S.markBusiness));
    await settle(tester);
    expect(find.text(S.allChecked), findsOneWidget);
    expect(find.text('${S.qrToCheck} (0)'), findsOneWidget);
  });

  testWidgets('adding the same QR payment twice asks first', (tester) async {
    await pumpApp(tester, seed: (repo) => loadSampleStall(repo, testNow));
    await tapText(tester, S.paymentsToCheck(1));

    Future<void> addEight() async {
      await tapText(tester, S.addQr);
      await tester.enterText(field(S.amount), '8');
      await tapText(tester, S.save);
    }

    await addEight();
    expect(find.text(S.addAnyway), findsNothing);
    await addEight();
    expect(find.text(S.addAnyway), findsOneWidget);
    await tapText(tester, S.cancel);
    expect(find.text(S.addAnyway), findsNothing);
    // Still open: nothing was added the second time.
    expect(field(S.amount), findsOneWidget);
  });

  testWidgets('deleting a QR payment asks first', (tester) async {
    await pumpApp(tester);
    await tapText(tester, S.setUpStall);
    await tester.enterText(field(S.stallNameLabel), 'Kuih Ani');
    await tapText(tester, S.save);
    await openAdd(tester, S.addQrPayment);
    await tester.enterText(field(S.amount), '8');
    await tapText(tester, S.save);
    await openMore(tester, S.qrPayments);
    await tapText(tester, '${S.qrChecked} (1)');
    Future<void> pressDelete() async {
      await tapText(tester, '+RM8.00');
      await tapText(tester, S.deleteQr);
      expect(find.text(S.deleteQrAsk), findsOneWidget);
    }

    await pressDelete();
    await tapText(tester, S.cancel);
    await pressBack(tester);
    expect(find.text('+RM8.00'), findsOneWidget);
    await pressDelete();
    await tapText(tester, S.delete);
    expect(find.text('+RM8.00'), findsNothing);
  });

  testWidgets('a statement upload tags stall QR rows', (tester) async {
    const csv =
        'Date,Description,Debit,Credit\n'
        '15/12/2026,DUITNOW QR RECEIVE FROM ALI,,8.00\n'
        '15/12/2026,GRABFOOD,23.40,\n';
    await pumpApp(
      tester,
      seed: (repo) => loadSampleStall(repo, testNow),
      overrides: [
        statementPickerProvider.overrideWithValue(
          () async =>
              (name: 'tng.csv', bytes: Uint8List.fromList(utf8.encode(csv))),
        ),
      ],
    );
    await tapTab(tester, S.tabMoney);
    await tapText(tester, S.uploadTitle);
    await tapText(tester, S.chooseStatement);
    expect(find.textContaining(S.stallQrTag), findsOneWidget);
    await tapText(tester, S.addRows(2));
    expect(find.text(S.addedRows(2) + S.qrFromStatement(1, 0)), findsOneWidget);
  });
}
