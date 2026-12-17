import 'package:flutter_test/flutter_test.dart';
import 'package:share2_money/money/categories.dart';
import 'package:share2_money/money/duplicates.dart';

void main() {
  test('statement key: date, amount, in or out, first 12 letters', () {
    final a = statementKey(
      DateTime(2026, 11, 3, 9),
      1250,
      Direction.moneyIn,
      'DuitNow QR from ALI BIN ABU',
    );
    final b = statementKey(
      DateTime(2026, 11, 3, 21),
      1250,
      Direction.moneyIn,
      'DUITNOW QR FROM SOMEONE',
    );
    expect(a, b);
    expect(a, '2026-11-3|1250|moneyIn|duitnow qr f');
    expect(
      statementKey(DateTime(2026, 11, 3), 1250, Direction.moneyIn, 'QR'),
      '2026-11-3|1250|moneyIn|qr',
    );
  });

  group('QR seen twice across screenshot and statement (bug 3)', () {
    final shot = QrSeen(
      id: 'shot1',
      at: DateTime(2026, 11, 3, 21, 4),
      sen: 800,
      dir: Direction.moneyIn,
      source: QrSource.screenshot,
    );

    test('same payment from the e-wallet statement is flagged', () {
      final stmt = QrSeen(
        id: 'st1',
        at: DateTime(2026, 11, 3, 21, 6),
        sen: 800,
        dir: Direction.moneyIn,
        source: QrSource.statement,
      );
      expect(possibleDuplicates(stmt, [shot]).single.id, 'shot1');
    });

    test('a statement with only the date is flagged on date and amount', () {
      final stmt = QrSeen(
        id: 'st2',
        at: DateTime(2026, 11, 3),
        sen: 800,
        dir: Direction.moneyIn,
        source: QrSource.statement,
        hasTime: false,
      );
      expect(possibleDuplicates(stmt, [shot]), hasLength(1));
    });

    test('not flagged: other time, amount, direction or day', () {
      QrSeen like({
        DateTime? at,
        int sen = 800,
        Direction dir = Direction.moneyIn,
      }) => QrSeen(
        id: 'n',
        at: at ?? DateTime(2026, 11, 3, 21, 4),
        sen: sen,
        dir: dir,
        source: QrSource.statement,
      );
      expect(
        possibleDuplicates(like(at: DateTime(2026, 11, 3, 21, 20)), [shot]),
        isEmpty,
      );
      expect(possibleDuplicates(like(sen: 801), [shot]), isEmpty);
      expect(
        possibleDuplicates(like(dir: Direction.moneyOut), [shot]),
        isEmpty,
      );
      expect(
        possibleDuplicates(like(at: DateTime(2026, 11, 4, 21, 4)), [shot]),
        isEmpty,
      );
    });

    test('never matches itself', () {
      expect(possibleDuplicates(shot, [shot]), isEmpty);
    });
  });

  group('pairing a statement with saved payments, one to one', () {
    QrSeen cup(String id, int h, int m, {bool time = true, int sen = 800}) =>
        QrSeen(
          id: id,
          at: DateTime(2026, 12, 15, h, m),
          sen: sen,
          dir: Direction.moneyIn,
          source: time ? QrSource.screenshot : QrSource.statement,
          hasTime: time,
        );

    test('the same cups pair up, none counted twice', () {
      final shots = [cup('a', 20, 1), cup('b', 20, 30), cup('c', 21, 5)];
      final stmt = [
        cup('1', 12, 0, time: false),
        cup('2', 12, 0, time: false),
        cup('3', 12, 0, time: false),
      ];
      final pairs = pairDuplicates(stmt, shots);
      expect(pairs.length, 3);
      expect(pairs.values.toSet(), {'a', 'b', 'c'});
    });

    test('more in the statement than saved: the rest are new', () {
      final pairs = pairDuplicates(
        [for (var i = 0; i < 5; i++) cup('$i', 12, 0, time: false)],
        [cup('a', 20, 1), cup('b', 20, 30)],
      );
      expect(pairs.keys, ['0', '1']);
    });

    test('different amounts never pair', () {
      expect(
        pairDuplicates(
          [cup('1', 12, 0, time: false, sen: 900)],
          [cup('a', 20, 1)],
        ),
        isEmpty,
      );
    });

    test('with times on both, the closest wins', () {
      final pairs = pairDuplicates(
        [cup('x', 20, 3)],
        [cup('far', 19, 59), cup('near', 20, 4)],
      );
      expect(pairs, {'x': 'near'});
    });
  });
}
