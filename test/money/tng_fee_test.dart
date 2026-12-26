import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/money/tng_fee.dart';

TngMonth jan(int collected) =>
    TngMonth(month: DateTime(2027), collected: collected);

void main() {
  test('up to RM4,000.00 the whole fee comes back', () {
    // RM4,000.00 × 0.5% = RM20.00, all refunded.
    final m = jan(400000);
    expect((m.fee, m.refund, m.cost, m.left), (2000, 2000, 0, 0));
    expect(m.overLimit, isFalse);
    // RM3,250.00 × 0.5% = RM16.25; RM750.00 to go.
    final less = jan(325000);
    expect((less.fee, less.refund, less.cost), (1625, 1625, 0));
    expect(less.left, 75000);
  });

  test('one sen over: the fee is on the whole month', () {
    final m = jan(400001);
    expect((m.fee, m.refund, m.cost, m.left), (2000, 0, 2000, 0));
    expect(m.overLimit, isTrue);
    // RM4,100.00 × 0.5% = RM20.50, not RM0.50 on the RM100.00 above.
    expect(jan(410000).cost, 2050);
  });

  test('no fee before 1 January 2027', () {
    final m = TngMonth(month: DateTime(2026, 12), collected: 500000);
    expect((m.hasFee, m.fee, m.refund, m.cost), (false, 0, 0, 0));
    expect(jan(500000).hasFee, isTrue);
  });

  test('the refund comes by the 20th of the next month', () {
    expect(jan(0).refundBy, DateTime(2027, 2, 20));
    final dec = TngMonth(month: DateTime(2027, 12), collected: 0);
    expect(dec.refundBy, DateTime(2028, 1, 20));
  });

  test('none, all, or part of the QR money, never more than all of it', () {
    expect(const TngAnswer(TngPart.none).of(5000), 0);
    expect(const TngAnswer(TngPart.all).of(5000), 5000);
    expect(const TngAnswer(TngPart.part, 3000).of(5000), 3000);
    expect(const TngAnswer(TngPart.part, 3000).of(2000), 2000);
    expect(TngPart.of(''), isNull);
    expect(TngPart.of('part'), TngPart.part);
  });
}
