import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:share2_money/money/allocate.dart';

void main() {
  test('matches the HTML alloc()', () {
    // Expected values from split.html alloc() run in Node.
    expect(allocate(1000, [1, 1, 1]), [334, 333, 333]);
    expect(allocate(2, [1, 1, 1, 1]), [1, 1, 0, 0]);
    expect(allocate(100, [1, 2, 3]), [17, 33, 50]);
  });

  test('ties go to the earlier position', () {
    expect(allocate(1, [1, 1]), [1, 0]);
    expect(allocate(2, [1, 1, 1]), [1, 1, 0]);
    expect(allocate(5, [3, 3]), [3, 2]);
  });

  test('all-zero weights share equally', () {
    expect(allocate(10, [0, 0, 0]), [4, 3, 3]);
    expect(allocate(0, [0, 0]), [0, 0]);
  });

  test('zero weight gets nothing when others have weight', () {
    expect(allocate(100, [0, 1, 1]), [0, 50, 50]);
  });

  test('rejects negative totals and weights', () {
    expect(() => allocate(-1, [1]), throwsArgumentError);
    expect(() => allocate(1, [1, -1]), throwsArgumentError);
    expect(() => allocate(1, []), throwsArgumentError);
    expect(allocate(0, []), isEmpty);
  });

  test('always adds up, never below zero, each within 1 sen of exact', () {
    final r = Random(7);
    for (var t = 0; t < 2000; t++) {
      final n = 1 + r.nextInt(8);
      final weights = [for (var i = 0; i < n; i++) r.nextInt(5000)];
      final total = r.nextInt(100000);
      final parts = allocate(total, weights);
      expect(parts.reduce((a, b) => a + b), total);
      final w = weights.every((x) => x == 0) ? List.filled(n, 1) : weights;
      final sum = w.reduce((a, b) => a + b);
      for (var i = 0; i < n; i++) {
        expect(parts[i], greaterThanOrEqualTo(0));
        // |part − total × w ÷ sum| < 1, in integers
        expect((parts[i] * sum - total * w[i]).abs(), lessThan(sum));
      }
    }
  });
}
