import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/app/strings.dart';
import 'package:share2_money/data/lock_repo.dart';
import 'package:share2_money/data/qr_picture_repo.dart';
import 'package:share2_money/data/stall_repo.dart';
import 'package:share2_money/features/stall/my_qr_screen.dart';
import 'package:share2_money/features/stall/stall_book.dart';
import 'package:share2_money/money/dates.dart';

import '../helpers.dart';
import 'accessibility_test.dart' show meetsAndroidRules;
import 'language_flow_test.dart' show expectNoEnglish;

final _dot = base64.decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9'
  'awAAAABJRU5ErkJggg==',
);

/// A stall that sold last Wednesday with RM50.00 to start, at its second
/// place.
Future<void> soldBefore(StallRepo repo) async {
  await repo.saveSetup(
    stallName: 'Kuih Ani',
    product: 'Kuih',
    places: const [
      PlaceDraft(name: 'Taman Melati', feeSen: 1500),
      PlaceDraft(name: 'Setia Jaya', feeSen: 2000),
    ],
  );
  final places = (await repo.load()).places;
  final id = await repo.startStall(
    night: day(2026, 12, 9),
    placeId: places[1].id,
    floatStartSen: 5000,
    feeSen: 2000,
    now: DateTime(2026, 12, 9, 18),
  );
  await repo.packUp(
    stallId: id,
    floatEndSen: 15000,
    qrTotalSen: 0,
    cashForSuppliesSen: 0,
    feeFromBox: false,
    goodsCostSen: 0,
    now: DateTime(2026, 12, 9, 23),
  );
}

void main() {
  tearDown(() => language = Language.english);

  testWidgets('a normal night is 1 tap to start and 6 to pack up', (
    tester,
  ) async {
    await pumpApp(
      tester,
      seed: (repo) async {
        await soldBefore(repo);
        await QrPictureRepo(repo.db).save(_dot);
      },
    );
    var taps = 0;
    Future<void> tap(String text) {
      taps++;
      return tapText(tester, text);
    }

    // Wednesday again: last Wednesday's place, fee and cash.
    expect(find.text('Setia Jaya'), findsOneWidget);
    expect(find.text(S.startWith('RM50.00')), findsOneWidget);
    await tap(S.startSelling);
    expect(taps, 1);
    // The seller's own QR shows by itself.
    expect(find.byType(QrPanel), findsOneWidget);

    await tap(S.packUp);
    await typeKeys(tester, '186.50');
    await tap(S.next);
    await typeKeys(tester, '8.40');
    await tap(S.next);
    await typeKeys(tester, '6.20');
    await tap(S.next);
    await tap(S.noGoods);
    // 186.50 − 50.00 + 6.20 = 142.70; + 8.40; − (20.00 + 6.20)
    expect(find.text('Profit tonight'), findsOneWidget);
    expect(find.text('RM124.90'), findsNWidgets(2));
    await tap(S.done);
    expect(taps, 7);
    expect(find.text(S.addDoneTonight), findsOneWidget);
  });

  testWidgets('saved as soon as the result shows, and Fix changes it', (
    tester,
  ) async {
    final db = await pumpApp(tester, seed: soldBefore);
    Future<List<int?>> saved() async {
      final s = (await tester.runAsync(() => StallRepo(db).load()))!;
      final st = s.stalls.last;
      return [st.floatEndSen, s.qrTotals['2026-12-16'], st.cashForSuppliesSen];
    }

    await tapText(tester, S.startSelling);
    await packUpWith(tester, cash: '186.50', qr: '8.40', paid: '6.20');
    expect(await saved(), [18650, 840, 620]); // before Done

    await tapText(tester, S.fix);
    expect(find.text('RM 186.50'), findsOneWidget);
    await typeKeys(tester, '40'); // the first key replaces it
    await tapText(tester, S.next);
    // Less than the starting cash: asked once, then it goes on.
    expect(find.text(S.cashLow('RM50.00')), findsOneWidget);
    await tapText(tester, S.next);
    await tapText(tester, S.next); // QR as before
    await tapText(tester, S.next); // paid from the box as before
    // 40.00 − 50.00 + 6.20 is below zero: it shows the working and goes
    // back to the box count, nothing saved.
    expect(find.text(S.cashBelowZeroTitle), findsOneWidget);
    expect(
      find.textContaining('RM3.80 = box at the end RM40.00'),
      findsOneWidget,
    );
    await tapText(tester, S.checkAgain);
    expect(find.text(S.packUpStep(1)), findsOneWidget);
    expect(await saved(), [18650, 840, 620]);
    await typeKeys(tester, '45');
    await tapText(tester, S.next);
    await tapText(tester, S.next);
    await tapText(tester, S.next); // QR as before
    await tapText(tester, S.next); // paid from the box as before
    await tapText(tester, S.noGoods);
    // 45.00 − 50.00 + 6.20 + 8.40 − 26.20
    expect(find.text('Loss tonight'), findsOneWidget);
    expect(find.text('RM16.60'), findsOneWidget);
    expect(await saved(), [4500, 840, 620]);
  });

  testWidgets('a double tap on Next does not skip the QR question', (
    tester,
  ) async {
    await pumpApp(tester, seed: soldBefore);
    await tapText(tester, S.startSelling);
    await tapText(tester, S.packUp);
    await typeKeys(tester, '100');
    final next = tester.getCenter(find.text(S.next));
    await tester.tapAt(next);
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tapAt(next);
    await settle(tester);
    expect(find.text(S.packUpStep(2)), findsOneWidget);

    // The phone's back button goes one question back.
    await pressBack(tester);
    expect(find.text(S.packUpStep(1)), findsOneWidget);
    expect(find.text('RM 100'), findsOneWidget);
    // From the first question it asks before leaving a half-done pack up.
    await pressBack(tester);
    expect(find.text(S.leavePackUpAsk), findsOneWidget);
    await tapText(tester, S.keepPackingUp);
    expect(find.text(S.packUpStep(1)), findsOneWidget);
    await pressBack(tester);
    await tapText(tester, S.leave);
    expect(find.text(S.packUp), findsOneWidget);
  });

  testWidgets('QR money is not counted twice, whichever comes first', (
    tester,
  ) async {
    final db = await pumpApp(tester, seed: soldBefore);
    Future<void> addQr(String amount) async {
      await tester.tap(find.text(S.tabAdd));
      await settle(tester);
      await tapText(tester, S.addQrPayment);
      await tester.enterText(field(S.amount), amount);
      await settle(tester);
      await tapText(tester, S.save);
    }

    Future<int> qrIn() async {
      final s = (await tester.runAsync(() => StallRepo(db).load()))!;
      final sum = s.qr.fold(0, (a, q) => a + q.sen);
      final total = s.qrTotals['2026-12-16'];
      return total == null || sum > total ? sum : total;
    }

    // Before pack up: the payment is inside the total, and is the least.
    await addQr('8');
    await tapText(tester, S.startSelling);
    await tapText(tester, S.packUp);
    await typeKeys(tester, '150');
    await tapText(tester, S.next);
    expect(find.text(S.qrAskHave(1, 'RM8.00')), findsOneWidget);
    expect(find.text('RM 8.00'), findsOneWidget);
    await typeKeys(tester, '5');
    await tapText(tester, S.next);
    expect(find.text(S.qrTooLow('RM8.00')), findsOneWidget);
    await tester.tap(find.byIcon(Icons.backspace_outlined));
    await typeKeys(tester, '30');
    await tapText(tester, S.next);
    await tapText(tester, S.nothingPaid);
    await tapText(tester, S.noGoods);
    // (150 − 50) + 30 − 20, not + 38
    expect(find.text('RM110.00'), findsNWidgets(2));
    await tapText(tester, S.done);

    // After pack up: the app asks if it is already in the total.
    await addQr('9');
    expect(find.text(S.inTotalAsk('RM30.00')), findsOneWidget);
    await tapText(tester, S.inTotalYes);
    expect(await qrIn(), 3000);
    await addQr('7');
    await tapText(tester, S.inTotalNo);
    expect(await qrIn(), 3700);
    expect(find.text('RM117.00'), findsOneWidget);
    await tapText(tester, S.tapForWorking);
    await scrollTo(
      tester,
      find.text(S.qrUsesTotal('RM37.00', 'RM24.00', 3)), // 8 + 9 + 7
    );
  });

  testWidgets('the cost of goods, and a fee paid from the box', (tester) async {
    final db = await pumpApp(tester, seed: soldBefore);
    Future<int> profit(DateTime night) async => StallBook.from(
      (await tester.runAsync(() => StallRepo(db).load()))!,
    ).night(night)!.profit;
    final tick = find.byType(CheckboxListTile);

    await tapText(tester, S.startSelling);
    await tapText(tester, S.packUp);
    // 50.00 start + 268.00 sold − 20.00 fee − 52.00 ice and helper
    await typeKeys(tester, '246');
    await tapText(tester, S.next);
    await typeKeys(tester, '145');
    await tapText(tester, S.next);
    expect(find.text(S.paidAskHelpFee), findsOneWidget);
    expect(find.text(S.feeFromBox('RM20.00')), findsOneWidget);
    expect(tester.widget<CheckboxListTile>(tick).value, isFalse);
    await tester.tap(tick);
    await settle(tester);
    await typeKeys(tester, '52');
    await tapText(tester, S.next);
    expect(find.text(S.goodsAskHelp), findsOneWidget); // no last time yet
    await typeKeys(tester, '182');
    await tapText(tester, S.seeResult);
    // 268.00 + 145.00 − 20.00 − 52.00 − 182.00
    expect(find.text('RM159.00'), findsNWidgets(2));
    expect(await profit(day(2026, 12, 16)), 15900);
    expect(
      find.text(
        'Cash sales RM268.00 = box at the end RM246.00 − starting cash '
        'RM50.00 + paid from the box RM52.00 + taken for yourself RM0.00 '
        '+ stall fee from the box RM20.00',
      ),
      findsOneWidget,
    );

    // Fix keeps the answers.
    await tapText(tester, S.fix);
    await tapText(tester, S.next);
    await tapText(tester, S.next);
    expect(tester.widget<CheckboxListTile>(tick).value, isTrue);
    await tapText(tester, S.next);
    expect(find.text('RM 182'), findsOneWidget);
    await tapText(tester, S.seeResult);
    expect(await profit(day(2026, 12, 16)), 15900);
  });

  testWidgets('the next night: the fee tick and last cost are remembered', (
    tester,
  ) async {
    await pumpApp(
      tester,
      seed: (repo) async {
        await soldBefore(repo);
        final last = (await repo.load()).stalls.single;
        await repo.updateStall(
          last.copyWith(feeFromBox: true, goodsCostSen: 18200),
        );
      },
    );
    await tapText(tester, S.startSelling);
    await tapText(tester, S.packUp);
    await typeKeys(tester, '100');
    await tapText(tester, S.next);
    await tapText(tester, S.noQrTonight);
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
      isTrue,
    );
    await tapText(tester, S.nothingPaid);
    expect(find.textContaining(S.goodsLast('RM182.00')), findsOneWidget);
  });

  testWidgets('no QR picture yet: selling offers to add one', (tester) async {
    await pumpApp(tester, seed: soldBefore);
    await tapText(tester, S.startSelling);
    await tapText(tester, S.addQrPicture);
    expect(find.text(S.myQrTitle), findsOneWidget);
  });

  testWidgets('the number keys fit a phone on its side', (tester) async {
    await pumpApp(tester, seed: soldBefore);
    await tapText(tester, S.startSelling);
    await tapText(tester, S.packUp);
    tester.view.physicalSize = const Size(1760, 990); // 640 × 360dp
    await settle(tester);
    expect(tester.takeException(), isNull);
    await scrollTo(tester, find.text(S.next));
    expect(tester.takeException(), isNull);
  });

  /// Visits every page of the night and runs [check] on each.
  Future<void> night(
    WidgetTester tester,
    Future<void> Function(String where) check,
  ) async {
    Future<void> tapIcon(IconData icon) async {
      await scrollTo(tester, find.byIcon(icon));
      await tester.tap(find.byIcon(icon));
      await settle(tester);
    }

    await check('start');
    await tapIcon(Icons.place_outlined);
    await check('place');
    await pressBack(tester);
    await tapIcon(Icons.payments_outlined);
    await check('starting cash');
    await pressBack(tester);
    await tapText(tester, S.startSelling);
    await check('selling');
    await tapText(tester, S.stallMore);
    await check('more');
    await pressBack(tester);
    await tapText(tester, S.packUp);
    await typeKeys(tester, '60');
    await check('cash');
    await tapText(tester, S.next);
    await check('QR');
    await typeKeys(tester, '8.40');
    await tapText(tester, S.next);
    await check('paid');
    await tapText(tester, S.nothingPaid);
    await check('goods');
    await tapText(tester, S.noGoods);
    await check('result');
    await tapText(tester, S.addDetails);
    await check('details');
    await pressBack(tester);
    await tapText(tester, S.done);
    await check('done');
  }

  for (final l in Language.values) {
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      testWidgets('${l.name}, ${theme.name}: accessibility and language', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await pumpApp(
          tester,
          seed: (repo) async {
            await soldBefore(repo);
            await LockRepo(repo.db).setLanguage(l);
            await LockRepo(repo.db).setTheme(theme);
          },
        );
        await night(tester, (where) async {
          if (l != Language.english) expectNoEnglish(tester, where);
          await meetsAndroidRules(tester);
        });
        semantics.dispose();
      });
    }
    testWidgets('${l.name}: 200% text on a small phone', (tester) async {
      await pumpApp(
        tester,
        textScale: 2,
        narrow: true,
        seed: (repo) async {
          await soldBefore(repo);
          await LockRepo(repo.db).setLanguage(l);
        },
      );
      await night(
        tester,
        (where) async => expect(tester.takeException(), isNull, reason: where),
      );
    });
  }
}
