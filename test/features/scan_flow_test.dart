import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/app/strings.dart';
import 'package:share2_money/features/common/photo_text.dart';
import 'package:share2_money/import/ocr.dart';

import '../helpers.dart';

/// Rows as the text reader returns them: names on the left and prices on
/// the right, as separate pieces.
List<OcrLine> photoOf(List<(String, String?)> rows) => [
  for (final (i, (left, right)) in rows.indexed) ...[
    OcrLine(left, 20, 100.0 + i * 40, 300, 130.0 + i * 40),
    if (right != null) OcrLine(right, 600, 102.0 + i * 40, 680, 132.0 + i * 40),
  ],
];

final mamak = photoOf(const [
  ('RESTORAN ALI MAJU', null),
  ('Table 12', null),
  ('3 Nasi Lemak Ayam', '36.00'),
  ('2 Ice Lemon Tea', '20.00'),
  ('2 Roti Canai', '4.00'),
  ('2 Teh Tarik', '6.00'),
  ('1 Maggi Goreng', '9.00'),
  ('Subtotal', '75.00'),
  ('Service Charge 10%', '7.50'),
  ('SST 6%', '4.95'),
  ('Member discount', '-1.00'),
  ('Rounding', '-0.05'),
  ('TOTAL', '87.40'),
  ('Cash', '100.00'),
]);

Future<void> openSplit(WidgetTester tester) async {
  await tester.tap(find.text(S.tabAdd));
  await settle(tester);
  await tapText(tester, S.addSplitBill);
}

void main() {
  testWidgets('scan a receipt: items, charges and what to check', (
    tester,
  ) async {
    final asked = <PhotoFrom>[];
    await pumpApp(
      tester,
      overrides: [
        photoPickerProvider.overrideWithValue((from) async {
          asked.add(from);
          return 'receipt.jpg';
        }),
        textReaderProvider.overrideWithValue((path) async => mamak),
      ],
    );
    await openSplit(tester);
    await tapText(tester, S.scanReceipt);
    expect(asked, [PhotoFrom.camera]);

    expect(find.text(S.scannedTitle), findsOneWidget);
    expect(find.textContaining('rounding'), findsOneWidget);
    // The items add up to the subtotal, so no warning.
    expect(find.textContaining('subtotal is'), findsNothing);
    // The discount wasn't taken as food.
    await tapText(tester, S.notReadRows(1));
    expect(find.text('Member discount -1.00'), findsOneWidget);
    for (final item in ['Nasi Lemak Ayam', 'Teh Tarik', 'Maggi Goreng']) {
      await scrollTo(tester, find.text(item));
      expect(find.text(item), findsOneWidget);
    }

    // One person had it all: straight to the shares.
    await addFriend(tester, 'Ali');
    await pickPerson(tester, S.everyone);
    for (final item in [
      'Nasi Lemak Ayam',
      'Ice Lemon Tea',
      'Roti Canai',
      'Teh Tarik',
      'Maggi Goreng',
    ]) {
      await tapText(tester, item);
    }
    await tapText(tester, S.seeShares);
    await scrollTo(
      tester,
      find.text('Receipt total RM87.45 matches the bill.'),
    );
    // This receipt prints SST on the service charge too (RM4.95): kept as
    // printed. RM87.45 ÷ 2 leaves an odd sen, so the rounding is explained.
    await scrollTo(tester, find.text(S.roundingNote));
    // The bill's title, from the shop name.
    await scrollTo(tester, find.text('Restoran Ali Maju'));
  });

  testWidgets('a photo with no items, a cancelled photo, a failed read', (
    tester,
  ) async {
    String? path = 'cat.jpg';
    var lines = photoOf(const [('Hello', null), ('This is a cat', null)]);
    await pumpApp(
      tester,
      overrides: [
        photoPickerProvider.overrideWithValue((from) async => path),
        textReaderProvider.overrideWithValue((p) async {
          if (p == 'broken.jpg') throw Exception('no');
          return lines;
        }),
      ],
    );
    await openSplit(tester);

    await tapText(tester, S.receiptFromGallery);
    expect(find.text(S.noItemsFound), findsOneWidget);
    expect(find.text(S.splitStart), findsOneWidget);
    await letSnackBarGo(tester);

    path = null;
    await tapText(tester, S.receiptFromGallery);
    expect(find.text(S.readingPhoto), findsNothing);
    expect(find.text(S.splitStart), findsOneWidget);

    path = 'broken.jpg';
    await tapText(tester, S.receiptFromGallery);
    expect(find.text(S.photoFailed), findsOneWidget);
    expect(find.text(S.readingPhoto), findsNothing);
    expect(find.text(S.splitStart), findsOneWidget);
    await letSnackBarGo(tester);

    // Start over once there are items, then scan.
    path = 'receipt.jpg';
    lines = mamak;
    await tapText(tester, S.trySampleReceipt);
    expect(find.text(S.sampleReceipt), findsOneWidget);
    await tester.tap(find.byTooltip('Show menu'));
    await settle(tester);
    await tapText(tester, S.startOver);
    await tapText(tester, S.scanReceipt);
    expect(find.text(S.sampleReceipt), findsNothing);
    expect(find.text(S.scannedTitle), findsOneWidget);
  });

  testWidgets('a scanned receipt at 200% text', (tester) async {
    await pumpApp(
      tester,
      textScale: 2,
      narrow: true,
      overrides: [
        photoPickerProvider.overrideWithValue((from) async => 'r.jpg'),
        textReaderProvider.overrideWithValue((path) async => mamak),
      ],
    );
    await openSplit(tester);
    await tapText(tester, S.scanReceipt);
    await tapText(tester, S.notReadRows(1));
    await scrollTo(tester, find.text(S.chargesTitle));
    expect(tester.takeException(), isNull);
  });
}
