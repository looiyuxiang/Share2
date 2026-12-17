import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/import/tng_parser.dart';

final today = DateTime(2026, 12, 17, 20);

void main() {
  test('TNG history: date under each payment, balance and failed left out', () {
    final r = parseScreenshot(const [
      'Transactions',
      'eWallet Balance  RM123.45',
      'DuitNow QR  +RM8.00',
      '17 Dec 2026, 7:45 PM  Successful',
      'Payment  -RM12.50',
      'Kedai Runcit Ah Seng',
      '17 Dec 2026, 6:02 PM',
      'Reload  +RM50.00',
      '16 Dec 2026, 10:15 AM',
      'Transfer  -RM20.00',
      '16 Dec 2026, 9:00 AM  Failed',
    ], today: today);
    expect(r.payments.map((p) => '$p'), [
      '+800 DuitNow QR @ 2026-12-17 19:45:00.000',
      '-1250 Payment · Kedai Runcit Ah Seng @ 2026-12-17 18:02:00.000',
      '+5000 Reload @ 2026-12-16 10:15:00.000',
    ]);
    expect(r.skipped, 1);
  });

  test('day headings over a list of times, in BM too', () {
    final r = parseScreenshot(const [
      'Hari ini',
      'DuitNow QR Received  RM5.00 +',
      '19:45',
      'DuitNow QR Received  RM5.00 +',
      '19:45',
      'Semalam',
      'Payment to Ais Batu Ah Kow  -RM15.00',
      '21:10',
    ], today: today);
    expect(r.payments.map((p) => '$p'), [
      '+500 DuitNow QR Received @ 2026-12-17 19:45:00.000',
      '+500 DuitNow QR Received @ 2026-12-17 19:45:00.000',
      '-1500 Payment to Ais Batu Ah Kow @ 2026-12-16 21:10:00.000',
    ]);
  });

  test('a bank app: amount on its own row, numeric dates with seconds', () {
    final r = parseScreenshot(const [
      'DuitNow QR Receive',
      '+8.00',
      '17/12/2026 19:45:22',
      'Fund Transfer',
      '-1,200.00',
      '15-12-2026 08:30:00',
    ], today: today);
    expect(r.payments.map((p) => '$p'), [
      '+800 DuitNow QR Receive @ 2026-12-17 19:45:00.000',
      '-120000 Fund Transfer @ 2026-12-15 08:30:00.000',
    ]);
  });

  test('a date without a year is the latest one not after today', () {
    final r = parseScreenshot(const [
      'DuitNow QR  +RM8.00',
      '17 Dec, 7:45 PM',
      'DuitNow QR  +RM6.00',
      '28 Dec, 1:00 PM',
      'Pay Ice Supplier  -RM30.00',
      'Dec 2',
    ], today: today);
    expect(
      [for (final p in r.payments) (p.at, p.hasTime)],
      [
        (DateTime(2026, 12, 17, 19, 45), true),
        (DateTime(2025, 12, 28, 13), true),
        (DateTime(2026, 12, 2), false),
      ],
    );
  });

  test('no sign: money in from its words', () {
    final r = parseScreenshot(const [
      'Payment received from ALI  RM7.00',
      '17 Dec 2026 7.45pm',
      'Shopee  RM25.90',
      '17 Dec 2026 8.10pm',
    ], today: today);
    expect(
      [for (final p in r.payments) (p.moneyIn, p.sen, p.at.hour)],
      [(true, 700, 19), (false, 2590, 20)],
    );
  });

  test('an amount is never read as a time, and no date means skipped', () {
    final r = parseScreenshot(const ['DuitNow QR  +RM8.00'], today: today);
    expect(r.payments, isEmpty);
    expect(r.skipped, 1);
  });

  test('screenshots that overlap: each payment once, repeats kept', () {
    ScreenshotPayment cup(int min) => ScreenshotPayment(
      at: DateTime(2026, 12, 17, 19, min),
      hasTime: true,
      description: 'DuitNow QR',
      sen: 800,
      moneyIn: true,
    );
    final ice = ScreenshotPayment(
      at: DateTime(2026, 12, 17, 18),
      hasTime: true,
      description: 'Ice',
      sen: 3000,
      moneyIn: false,
    );
    final merged = mergeScreenshots([
      [cup(45), cup(45), cup(45), cup(50)],
      [cup(45), cup(45), ice],
    ]);
    expect(merged.where((p) => p == cup(45)), hasLength(3));
    expect(merged, hasLength(5));
    expect(merged.first, cup(50));
    expect(merged.last, ice);
  });
}
