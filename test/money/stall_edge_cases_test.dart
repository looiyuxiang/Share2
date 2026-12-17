// Extra stall money cases carried over from the cloud copy's ledger tests,
// rewritten for this repo's calcNight / spreadStock / stallMonth.
import 'package:flutter_test/flutter_test.dart';
import 'package:share2_money/money/dates.dart';
import 'package:share2_money/money/stall.dart';

void main() {
  test('cash taken for yourself is a sale, not a cost', () {
    // Float back where it started, but RM20.00 went to your pocket.
    final n = calcNight(
      date: day(2026, 12, 1),
      stalls: const [
        StallEntry(floatStart: 5000, floatEnd: 5000, cashTaken: 2000),
      ],
    );
    expect(n.cashSales, 2000);
    expect(n.costs, 0);
    expect(n.profit, 2000);
  });

  test('a night with only QR money counts as a selling night', () {
    final n = calcNight(date: day(2026, 12, 3), qrIn: 500);
    expect(n.selling, isTrue);
    final m = stallMonth([n]);
    expect(m.nights, 1);
    expect(m.profit, 500);
    expect(m.perNight, 500);
  });

  test('not packed up and no QR: not a selling night', () {
    final n = calcNight(
      date: day(2026, 12, 1),
      stalls: const [StallEntry(floatStart: 5000)],
    );
    expect(n.selling, isFalse);
    expect(stallMonth([n]).nights, 0);
    expect(stallMonth([n]).perNight, isNull);
  });

  test('two stalls with nothing to weigh by share QR evenly', () {
    final n = calcNight(
      date: day(2026, 12, 5),
      stalls: const [
        StallEntry(floatStart: 5000, floatEnd: 5000),
        StallEntry(floatStart: 5000, floatEnd: 5000),
      ],
      qrIn: 1001,
    );
    expect(n.splitBy, SplitBy.cashSales);
    expect(n.stalls.map((s) => s.qrIn), [501, 500]);
    expect(n.stalls.fold(0, (a, s) => a + s.qrIn), 1001);
  });

  test('stock is not charged to nights before it was bought', () {
    final spread = spreadStock(
      [
        StockBuy(
          id: 'm',
          name: 'Milk',
          date: day(2026, 12, 1),
          cost: 900,
          nights: 3,
        ),
      ],
      [day(2026, 11, 30), day(2026, 12, 2)],
    );
    expect(spread.on(day(2026, 11, 30)), isEmpty);
    expect(spread.on(day(2026, 12, 2)).single.sen, 300);
    expect(spread.nightsUsed['m'], 1);
  });

  test('stock split three ways always adds up to the cost', () {
    final nights = [day(2026, 12, 1), day(2026, 12, 2), day(2026, 12, 4)];
    final spread = spreadStock(
      [
        StockBuy(
          id: 'c',
          name: 'Cups',
          date: day(2026, 12, 1),
          cost: 1000,
          nights: 3,
        ),
      ],
      nights,
    );
    final parts = [for (final d in nights) spread.on(d).single.sen];
    expect(parts.reduce((a, b) => a + b), 1000);
    expect(parts.every((p) => p == 333 || p == 334), isTrue);
  });
}
