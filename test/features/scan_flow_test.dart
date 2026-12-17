import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/app/strings.dart';
import 'package:share2_money/features/split/receipt_scan.dart';
import 'package:share2_money/import/receipt_parser.dart';

import '../helpers.dart';

/// Gives back a fixed photo's text instead of opening the camera.
class FakeReader implements ReceiptReader {
  FakeReader(this.rows);
  final List<String>? rows;
  ReceiptSource? asked;

  @override
  Future<List<ReceiptPiece>?> read(ReceiptSource source) async {
    asked = source;
    if (rows == null) return null;
    return [
      for (final (i, r) in rows!.indexed)
        ReceiptPiece(
          r,
          left: 10,
          top: i * 40.0,
          right: 400,
          bottom: i * 40.0 + 30,
        ),
    ];
  }
}

Future<void> scanFromPlus(WidgetTester tester) async {
  await tester.tap(find.text(S.tabAdd));
  await settle(tester);
  await tapText(tester, S.addScanSplit);
  await tapText(tester, S.scanGallery);
}

void main() {
  testWidgets('＋ → scan a receipt: items, charges and checks filled in', (
    tester,
  ) async {
    final reader = FakeReader([
      'Kedai Kopi Hock Lee',
      '2 Nasi Lemak  24.00',
      'Teh Tarik  3.00',
      'Sub Total  27.00',
      'Service Charge 10%  2.70',
      'SST 6%  1.78',
      'Total  31.48',
      'Cash  50.00',
    ]);
    await pumpApp(
      tester,
      overrides: [receiptReaderProvider.overrideWithValue(reader)],
    );
    await scanFromPlus(tester);

    expect(reader.asked, ReceiptSource.gallery);
    expect(find.text(S.scanFound(2)), findsOneWidget);
    expect(find.text('Kedai Kopi Hock Lee'), findsWidgets);
    expect(find.text('Nasi Lemak'), findsOneWidget);
    expect(find.text('Teh Tarik'), findsOneWidget);
    expect(find.text(S.scannedNote), findsOneWidget);
    expect(find.text(S.subtotalMatches('RM27.00')), findsOneWidget);
    // Cash is a payment, not food.
    expect(find.text('Cash'), findsNothing);
  });

  testWidgets('an unreadable photo says so and changes nothing', (
    tester,
  ) async {
    await pumpApp(
      tester,
      overrides: [
        receiptReaderProvider.overrideWithValue(FakeReader(['blur', '###'])),
      ],
    );
    await scanFromPlus(tester);
    expect(find.text(S.scanFailed), findsOneWidget);
    expect(find.text(S.noItems), findsOneWidget);
  });

  testWidgets('cancelling the photo leaves the bill as it was', (tester) async {
    await pumpApp(
      tester,
      overrides: [receiptReaderProvider.overrideWithValue(FakeReader(null))],
    );
    await scanFromPlus(tester);
    expect(find.text(S.noItems), findsOneWidget);
    expect(find.text(S.scanFailed), findsNothing);
  });
}
