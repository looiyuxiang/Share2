import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/app/strings.dart';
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

    // Start: the first place is picked, with its fee.
    await tapText(tester, S.startSelling);
    await tester.enterText(field(S.floatStart), '50');
    await tapText(tester, S.startSelling);
    expect(find.text(S.selamatBerniaga), findsOneWidget);
    expect(find.text(S.sellingAt('Taman Melati', '7:00 PM')), findsOneWidget);
    await letSnackBarGo(tester);

    // Pack up
    await tapText(tester, S.packUp);
    await tester.enterText(field(S.floatEnd), '320.50');
    await tester.enterText(field(S.soldLabel), '40');
    await settle(tester);
    expect(
      find.text(
        'Cash sales RM270.50 = float at end RM320.50 − float at start RM50.00 '
        '+ cash for supplies RM0.00 + cash taken RM0.00',
      ),
      findsOneWidget,
    );
    await tapText(tester, S.packUp);

    expect(find.text('Profit RM255.50'), findsWidgets);
    expect(
      find.text('Profit RM255.50 = cash RM270.50 + QR RM0.00 − costs RM15.00'),
      findsOneWidget,
    );

    // The night's detail
    await tapText(tester, S.tapForWorking);
    expect(
      find.text(
        'Costs RM15.00 = stall fee RM15.00 + cash for supplies RM0.00 '
        '+ QR out RM0.00 + stock RM0.00',
      ),
      findsOneWidget,
    );
    // RM270.50, RM15.00 and RM255.50 ÷ 40.
    await scrollTo(tester, find.text('Each = night total ÷ 40 sold'));
    expect(find.text('RM6.76'), findsOneWidget);
    expect(find.text('RM0.38'), findsOneWidget);
    expect(find.text('RM6.39'), findsOneWidget);
  });

  testWidgets('a red error goes away once the value is right', (tester) async {
    await pumpApp(tester);
    await tapText(tester, S.setUpStall);
    expect(find.text(S.needStallName), findsNothing);
    await tapText(tester, S.save);
    expect(find.text(S.needStallName), findsOneWidget);
    await tester.enterText(field(S.stallNameLabel), 'Kuih Ani');
    await settle(tester);
    expect(find.text(S.needStallName), findsNothing);
    await tapText(tester, S.save);

    await tapText(tester, S.startSelling);
    await tester.enterText(field(S.floatStart), '50');
    await tapText(tester, S.startSelling);
    await letSnackBarGo(tester);
    await tapText(tester, S.packUp);
    await tapText(tester, S.packUp);
    expect(find.text(S.enterAmount), findsOneWidget);
    await tester.enterText(field(S.floatEnd), '186.50');
    await settle(tester);
    expect(find.text(S.enterAmount), findsNothing);
  });

  testWidgets('a wrong amount is refused, not guessed', (tester) async {
    await pumpApp(tester, seed: (repo) => loadSampleStall(repo, testNow));
    await tapText(tester, S.startSelling);
    await tester.enterText(field(S.floatStart), '12.345');
    await tapText(tester, S.startSelling);
    expect(find.text(S.amountHint), findsOneWidget);
  });

  testWidgets('sample stall: report, calendar and clearing', (tester) async {
    await pumpApp(tester, seed: (repo) => loadSampleStall(repo, testNow));
    expect(find.text(S.sampleNote), findsOneWidget);
    expect(find.text(S.paymentsToCheck(1)), findsOneWidget);

    await tapText(tester, S.report);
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
    expect(find.text(S.monthConclusion), findsOneWidget);
    expect(find.text(S.stallMadeMoney), findsOneWidget);
    expect(
      find.textContaining(RegExp(r'^= RM[\d,.]+ ÷ \d+ nights')),
      findsOneWidget,
    );
    await tapText(tester, S.fullBreakdown);
    expect(find.text(S.profitEach), findsOneWidget);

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
    await tester.tap(cell);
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
    await tapText(tester, S.report);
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

  testWidgets('two stalls open: + asks which one to pack up', (tester) async {
    await pumpApp(tester);
    await tapText(tester, S.setUpStall);
    await tester.enterText(field(S.stallNameLabel), 'Matcha Kita');
    await tester.enterText(field(S.placeName), 'Taman Melati');
    await tapText(tester, S.save);
    await tapText(tester, S.startSelling);
    await tester.enterText(field(S.floatStart), '50');
    await tapText(tester, S.startSelling);
    await letSnackBarGo(tester);
    await tapText(tester, S.anotherStall);
    await tapText(tester, S.more);
    await tester.enterText(field(S.runBy), 'Adik');
    await tester.enterText(field(S.floatStart), '30');
    await tapText(tester, S.startSelling);
    await letSnackBarGo(tester);

    await tester.tap(find.text(S.tabAdd));
    await settle(tester);
    expect(find.text(S.addDoneTonight), findsNWidgets(2));
    expect(find.text('Taman Melati · Adik'), findsOneWidget);
    await tester.tap(find.text('Taman Melati · Adik'));
    await settle(tester);
    expect(find.text(S.floatEnd), findsOneWidget);
  });
}
