import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/app/strings.dart';
import 'package:share2_money/features/common/photo_text.dart';
import 'package:share2_money/features/stall/sample_stall.dart';

import '../helpers.dart';
import 'scan_flow_test.dart' show photoOf;

final screenA = photoOf(const [
  ('Transactions', null),
  ('eWallet Balance', 'RM123.45'),
  ('DuitNow QR', '+RM8.00'),
  ('16 Dec 2026, 6:45 PM', null),
  ('Payment', '-RM30.00'),
  ('Ais Batu Ah Kow', null),
  ('16 Dec 2026, 5:00 PM', null),
  ('Transfer', '-RM20.00'),
  ('16 Dec 2026, 4:00 PM  Failed', null),
]);

/// Overlaps screen A: the RM8.00 is the same payment.
final screenB = photoOf(const [
  ('DuitNow QR', '+RM6.00'),
  ('16 Dec 2026, 6:50 PM', null),
  ('DuitNow QR', '+RM8.00'),
  ('16 Dec 2026, 6:45 PM', null),
]);

Future<void> openScreenshots(WidgetTester tester) async {
  await tester.tap(find.text(S.tabAdd));
  await settle(tester);
  await tapText(tester, S.addRead);
  await tapText(tester, S.addScreenshots);
}

void main() {
  testWidgets('add TNG screenshots: read, check, add the ticked ones', (
    tester,
  ) async {
    final db = await pumpApp(
      tester,
      seed: (repo) async {
        await loadSampleStall(repo, testNow);
        // Already added by hand: the RM30.00 ice.
        await repo.addQr(
          at: DateTime(2026, 12, 16, 17, 2),
          sen: 3000,
          moneyIn: false,
          source: 'hand',
          description: 'Ais',
          decision: 'business',
        );
      },
      overrides: [
        photosPickerProvider.overrideWithValue(() async => ['a.png', 'b.png']),
        textReaderProvider.overrideWithValue(
          (path) async => path == 'a.png' ? screenA : screenB,
        ),
      ],
    );
    await openScreenshots(tester);
    expect(find.text(S.screenshotsWhy), findsOneWidget);
    await tapText(tester, S.pickScreenshots);

    expect(find.text(S.foundPayments(3)), findsOneWidget);
    expect(find.text(S.alreadyHaveQr(1)), findsOneWidget);
    expect(find.text(S.leftOutPayments(1)), findsOneWidget);
    expect(find.textContaining(S.sameQrTag), findsOneWidget);
    expect(find.text('Payment · Ais Batu Ah Kow'), findsOneWidget);
    expect(find.text('+RM8.00'), findsOneWidget);
    expect(find.text('−RM30.00'), findsOneWidget);

    // The RM6.00 isn't wanted.
    await tester.tap(find.text('+RM6.00'));
    await settle(tester);
    await tapText(tester, S.addPayments(1));
    expect(find.text(S.addedQr(1)), findsOneWidget);

    final added = await tester.runAsync(
      () => (db.select(
        db.qrPayments,
      )..where((q) => q.source.equals('screenshot'))).get(),
    );
    expect(
      [for (final q in added!) (q.sen, q.moneyIn, q.decision)],
      [(800, true, null)],
    );
    expect(added.single.at, DateTime(2026, 12, 16, 18, 45));
    expect(added.single.night, '2026-12-16');
  });

  testWidgets('screenshots with no payments, and a cancelled pick', (
    tester,
  ) async {
    var paths = <String>['cat.png'];
    await pumpApp(
      tester,
      seed: (repo) => loadSampleStall(repo, testNow),
      overrides: [
        photosPickerProvider.overrideWithValue(() async => paths),
        textReaderProvider.overrideWithValue(
          (path) async => photoOf(const [('A cat', null)]),
        ),
      ],
    );
    await openScreenshots(tester);
    await tapText(tester, S.pickScreenshots);
    expect(find.text(S.noPaymentsFound), findsOneWidget);
    expect(find.text(S.pickScreenshots), findsOneWidget);

    paths = [];
    await tapText(tester, S.pickScreenshots);
    expect(find.text(S.readingPhoto), findsNothing);
    expect(find.text(S.pickScreenshots), findsOneWidget);
  });

  testWidgets('the screenshots review at 200%', (tester) async {
    await pumpApp(
      tester,
      textScale: 2,
      narrow: true,
      seed: (repo) => loadSampleStall(repo, testNow),
      overrides: [
        photosPickerProvider.overrideWithValue(() async => ['a.png']),
        textReaderProvider.overrideWithValue((path) async => screenA),
      ],
    );
    await openScreenshots(tester);
    await tapText(tester, S.pickScreenshots);
    await scrollTo(tester, find.text(S.pickMoreScreenshots));
    expect(find.byType(Checkbox), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
