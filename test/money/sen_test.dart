import 'package:flutter_test/flutter_test.dart';
import 'package:share2_money/money/sen.dart';

void main() {
  group('parseSen reads typed amounts straight into sen', () {
    const ok = {
      '12': 1200,
      '12.5': 1250,
      '12.50': 1250,
      '0.1': 10,
      '.5': 50,
      '5.': 500,
      '1,234.56': 123456,
      'RM 8': 800,
      'rm8.90': 890,
      ' 0.29 ': 29, // 0.29 * 100 is 28.999... as a double
      '19.99': 1999,
      '1234567.89': 123456789,
    };
    ok.forEach((input, sen) {
      test('"$input" → $sen', () => expect(parseSen(input), sen));
    });

    for (final bad in [
      '',
      ' ',
      '.',
      'RM',
      '-5',
      '1.234',
      '12,34',
      'abc',
      '1.2.3',
      '5e3',
    ]) {
      test('"$bad" is not an amount', () => expect(parseSen(bad), isNull));
    }
  });

  group('rm', () {
    test('2 decimals and thousands', () {
      expect(rm(0), 'RM0.00');
      expect(rm(5), 'RM0.05');
      expect(rm(8450), 'RM84.50');
      expect(rm(123456789), 'RM1,234,567.89');
      expect(rm(100000), 'RM1,000.00');
    });
    test('negative uses the minus sign, sign adds +', () {
      expect(rm(-500), '−RM5.00');
      expect(rm(500, sign: true), '+RM5.00');
      expect(rm(0, sign: true), 'RM0.00');
      expect(rm(-500, sign: true), '−RM5.00');
    });
  });

  group('roundDiv matches JavaScript Math.round', () {
    test('halves go up toward +infinity', () {
      expect(roundDiv(5, 2), 3);
      expect(roundDiv(-5, 2), -2); // Dart's (-2.5).round() is -3
      expect(roundDiv(-7, 2), -3);
      expect(roundDiv(7, -2), -3);
      expect(roundDiv(-250, 100), -2);
    });
    test('ordinary rounding', () {
      expect(roundDiv(10, 3), 3);
      expect(roundDiv(20, 3), 7);
      expect(roundDiv(-10, 3), -3);
      expect(roundDiv(-20, 3), -7);
      expect(roundDiv(0, 9), 0);
    });
    test('floorDiv and ceilDiv', () {
      expect(floorDiv(-1, 3), -1);
      expect(floorDiv(7, 2), 3);
      expect(ceilDiv(7, 2), 4);
      expect(ceilDiv(-7, 2), -3);
    });
    test('percentOf uses basis points', () {
      expect(percentOf(10390, 1000), 1039);
      expect(percentOf(11429, 600), 686); // 685.74
      expect(percentOf(25, 1000), 3); // 2.5 rounds up
    });
  });
}
