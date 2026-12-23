import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/app/strings.dart';
import 'package:share2_money/features/calendar/month_grid.dart';
import 'package:share2_money/features/stall/sample_stall.dart';

import '../helpers.dart';

void main() {
  testWidgets('set up, start selling, pack up: untung with working', (
    tester,
  ) async {
    await pumpApp(tester);

    // Setup
    await tapText(tester, S.setUpStall);
    await tester.enterText(field(S.stallNameLabel), 'Matcha Kita');
    await tester.enterText(field(S.placeName), 'Taman Melati');
    await tester.enterText(field(S.stallFee), '15');
    await tapText(tester, S.save);
    expect(find.text(S.readyTonight), findsOneWidget);
    expect(find.text('Matcha Kita'), findsOneWidget);

    // Start: the first place is picked, with its fee. The starting cash is
    // asked once, the first time.
    expect(find.text('Taman Melati'), findsOneWidget);
    expect(find.text(S.feeLine('RM15.00')), findsOneWidget);
    await startFirstNight(tester);
    expect(find.text(S.sellingAt('Taman Melati', '7:00 PM')), findsOneWidget);

    // Pack up: three questions
    await packUpWith(tester, cash: '320.50', qr: '8.4', paid: '6.20');
    expect(find.text('Profit tonight'), findsOneWidget);
    // 276.70 + 8.40 − 21.20
    expect(find.text('RM263.90'), findsNWidgets(2));
    expect(
      find.text(
        'Cash sales RM276.70 = box at the end RM320.50 − starting cash RM50.00 '
        '+ paid from the box RM6.20 + taken for yourself RM0.00',
      ),
      findsOneWidget,
    );

    // Number sold is one tap away.
    await tapText(tester, S.addDetails);
    await tester.enterText(field(S.soldLabel), '40');
    await tapText(tester, S.save);
    await tapText(tester, S.done);

    expect(find.text(S.addDoneTonight), findsOneWidget);
    expect(
      find.text('Profit RM263.90 = cash RM276.70 + QR RM8.40 − costs RM21.20'),
      findsOneWidget,
    );

    // The night's detail
    await tapText(tester, S.tapForWorking);
    expect(
      find.text(
        'Costs RM21.20 = stall fee RM15.00 + paid from the box RM6.20 '
        '+ paid by QR RM0.00 + stock RM0.00',
      ),
      findsOneWidget,
    );
    // RM285.10, RM21.20 and RM263.90 ÷ 40.
    await scrollTo(tester, find.text('Each = night total ÷ 40 sold'));
    expect(find.text('RM7.13'), findsOneWidget);
    expect(find.text('RM0.53'), findsOneWidget);
    expect(find.text('RM6.60'), findsOneWidget);
  });

  testWidgets('a red error goes away once the value is right', (tester) async {
    await pumpApp(tester);
    await tapText(tester, S.setUpStall);
    expect(find.text(S.needStallName), findsNothing);
    await tapText(tester, S.save);
    // The name field is at the top, above the places and schedule.
    await scrollTo(tester, field(S.stallNameLabel));
    expect(find.text(S.needStallName), findsOneWidget);
    await tester.enterText(field(S.stallNameLabel), 'Kuih Ani');
    await settle(tester);
    expect(find.text(S.needStallName), findsNothing);
    await tapText(tester, S.save);

    // The same on a night that is fixed later.
    await startFirstNight(tester);
    await packUpWith(tester, cash: '186.50');
    await tapText(tester, S.done);
    await tapText(tester, S.tapForWorking);
    await scrollTo(tester, find.byIcon(Icons.edit_outlined));
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await settle(tester);
    await tester.enterText(field(S.floatEnd), '');
    await settle(tester);
    await tapText(tester, S.save);
    expect(find.text(S.enterAmount), findsOneWidget);
    await tester.enterText(field(S.floatEnd), '12.345');
    await settle(tester);
    expect(find.text(S.amountHint), findsOneWidget); // refused, not guessed
    await tester.enterText(field(S.floatEnd), '190');
    await settle(tester);
    expect(find.text(S.amountHint), findsNothing);
    await tester.enterText(field(S.qrTotalLabel), '10');
    await settle(tester);
    await tapText(tester, S.save);
    // 190 − 50 + 10 = 150
    expect(find.text('Profit RM150.00'), findsOneWidget);
  });

  testWidgets('sample stall: report, calendar and clearing', (tester) async {
    await pumpApp(tester, seed: (repo) => loadSampleStall(repo, testNow));
    expect(find.text(S.sampleNote), findsOneWidget);
    expect(find.text(S.paymentsToCheck(1)), findsOneWidget);

    await openMore(tester, S.report);
    expect(find.text(S.bestSpots), findsOneWidget);
    expect(find.text('Pasar Malam Bukit Indah'), findsOneWidget);
    await scrollTo(tester, find.textContaining('on the 4 weeks before'));
    expect(find.textContaining('on the 4 weeks before'), findsOneWidget);
    await scrollTo(tester, find.text('Matcha powder 1kg'));
    expect(find.text('Matcha powder 1kg'), findsOneWidget);
    await tester.pageBack();
    await settle(tester);

    await tester.tap(find.text(S.tabCalendar).last);
    await settle(tester);
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text(S.profitLabel), findsOneWidget);
    expect(find.textContaining('= sales RM'), findsOneWidget);
    // The newest night is at the bottom, ready to open.
    expect(
      find.descendant(
        of: find.byType(DayCard),
        matching: find.text('Tue 15 Dec'),
      ),
      findsOneWidget,
    );
    await tapText(tester, S.fullBreakdown);
    expect(find.text(S.monthConclusion), findsOneWidget);
    expect(find.text(S.stallMadeMoney), findsOneWidget);
    expect(
      find.textContaining(RegExp(r'^= RM[\d,.]+ ÷ \d+ nights')),
      findsOneWidget,
    );
    await scrollTo(tester, find.text(S.profitEach));
    expect(find.text(S.profitEach), findsOneWidget);
    await pressBack(tester);

    await scrollToTop(tester);
    await tester.tap(find.byTooltip(S.prevMonth));
    await settle(tester);
    expect(find.text('November 2026'), findsOneWidget);

    await tester.tap(find.text(S.tabStall).last);
    await settle(tester);
    await tapText(tester, S.clearSample);
    expect(find.text(S.stallEmpty), findsOneWidget);
  });

  testWidgets('calendar day opens the night', (tester) async {
    await pumpApp(tester, seed: (repo) => loadSampleStall(repo, testNow));
    await tester.tap(find.text(S.tabCalendar).last);
    await settle(tester);
    // 15 Dec 2026 is a Tuesday: a sample night at Taman Melati.
    final cell = find.bySemanticsLabel(
      RegExp(r'^Tue 15 Dec, (Profit|Loss) RM'),
    );
    expect(cell, findsOneWidget);
    // Another day first: one tap shows it at the bottom, and stays here.
    await tester.tap(find.bySemanticsLabel(RegExp(r'^Mon 14 Dec')));
    await settle(tester);
    expect(find.text(S.nothingThisNight), findsOneWidget);
    await tester.tap(cell);
    await settle(tester);
    expect(find.text('Tue 15 Dec 2026'), findsNothing);
    await tester.tap(find.byType(DayCard));
    await settle(tester);
    expect(find.text('Tue 15 Dec 2026'), findsOneWidget);
    await scrollTo(tester, find.text(S.notSelling));
    expect(find.text(S.notSelling), findsOneWidget);
  });

  testWidgets('200% text: tonight, report and calendar fit', (tester) async {
    await pumpApp(
      tester,
      textScale: 2,
      seed: (repo) => loadSampleStall(repo, testNow),
    );
    expect(tester.takeException(), isNull);
    await openMore(tester, S.report);
    expect(tester.takeException(), isNull);
    await tester.pageBack();
    await settle(tester);
    await tester.tap(find.text(S.tabCalendar).last);
    await settle(tester);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text(S.tabAdd).last);
    await settle(tester);
    await tapText(tester, S.addBoughtStock);
    expect(tester.takeException(), isNull);
    expect(find.text(S.stockName), findsOneWidget);
  });

  testWidgets('two stalls open: Pack up asks which one', (tester) async {
    await pumpApp(tester);
    await tapText(tester, S.setUpStall);
    await tester.enterText(field(S.stallNameLabel), 'Matcha Kita');
    await tester.enterText(field(S.placeName), 'Taman Melati');
    await tapText(tester, S.save);
    await startFirstNight(tester);
    await openMore(tester, S.anotherStall);
    await tester.enterText(find.byType(TextField), 'Adik');
    await tapText(tester, S.startSelling); // the same starting cash
    expect(
      find.text(S.sellingAt('Taman Melati · Adik', '7:00 PM')),
      findsOneWidget,
    );

    await tapText(tester, S.packUp);
    expect(find.text(S.whichStall), findsOneWidget);
    await tapText(tester, 'Taman Melati · Adik');
    expect(find.text(S.floatEnd), findsOneWidget);
    await typeKeys(tester, '100');
    await tapText(tester, S.next);
    await typeKeys(tester, '30');
    await tapText(tester, S.next);
    await tapText(tester, S.nothingPaid);
    await tapText(tester, S.noGoods);
    await tapText(tester, S.done);

    // The other stall: the QR total is for the night, not on top.
    await tapText(tester, S.packUp);
    await typeKeys(tester, '80');
    await tapText(tester, S.next);
    expect(find.text(S.qrAskAgain('RM30.00')), findsOneWidget);
    expect(find.text('RM 30.00'), findsOneWidget);
    await typeKeys(tester, '45'); // the first key replaces the old total
    await tapText(tester, S.next);
    await tapText(tester, S.nothingPaid);
    await tapText(tester, S.noGoods);
    // (100 − 50) + (80 − 50) + 45
    expect(find.text('RM125.00'), findsWidgets);
  });
}
