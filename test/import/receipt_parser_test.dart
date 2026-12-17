import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/import/receipt_parser.dart';

/// Pieces laid out like a photo: each entry is a row; a row given as a list
/// is read as separate pieces (name left, price right), as ML Kit often
/// does. Heights wobble a little, as they do on a real photo.
List<ReceiptPiece> photo(List<Object> rows) {
  final out = <ReceiptPiece>[];
  for (final (i, r) in rows.indexed) {
    final top = 100.0 + i * 40 + (i.isOdd ? 3 : 0);
    final parts = r is List ? r.cast<String>() : [r as String];
    for (final (j, t) in parts.indexed) {
      // Right-hand pieces are given first sometimes; order by x must win.
      final left = j == 0 ? 20.0 : 500.0 + j;
      out.add(
        ReceiptPiece(
          t,
          left: left,
          top: top + j,
          right: left + 200,
          bottom: top + 28 + j,
        ),
      );
    }
  }
  // ML Kit returns blocks in no fixed order.
  return out.reversed.toList();
}

void main() {
  group('amounts', () {
    test('two decimals only, with RM, commas and minus', () {
      expect(amountsIn('Nasi Lemak 12.00'), [1200]);
      expect(amountsIn('Total RM1,234.50'), [123450]);
      expect(amountsIn('Rounding -0.02'), [-2]);
      expect(amountsIn('Table 7  Pax 3'), isEmpty);
      expect(amountsIn('2 @ 3.50  7.00'), [350, 700]);
      expect(amountsIn('Teh 3,50'), [350]);
    });
  });

  test('rows: pieces at the same height join left to right', () {
    final rows = rowsOf(
      photo([
        'RESTORAN ALI MAJU',
        ['Nasi Lemak Ayam', '36.00'],
        ['Teh Tarik', '6.00'],
      ]),
    );
    expect(rows, [
      'RESTORAN ALI MAJU',
      'Nasi Lemak Ayam  36.00',
      'Teh Tarik  6.00',
    ]);
  });

  test('a mamak receipt: items, service charge, SST, total', () {
    final r = parseReceipt(
      rowsOf(
        photo([
          'RESTORAN ALI MAJU',
          'No. 12, Jalan Universiti, 81310 Skudai',
          'Tel: 07-555 1234',
          'Table 7   Pax 4',
          'Date: 16/12/2026 21:42',
          ['3 Nasi Lemak Ayam', '36.00'],
          ['2 Ice Lemon Tea', '20.00'],
          ['Roti Canai x2', '4.00'],
          ['Teh Tarik  2', '6.00'],
          ['Maggi Goreng', '9.00'],
          ['Subtotal', '75.00'],
          ['Service Charge 10%', '7.50'],
          ['SST 6%', '4.95'],
          ['Rounding', '0.00'],
          ['TOTAL', 'RM87.45'],
          ['Cash', '100.00'],
          ['Change', '12.55'],
          'Terima kasih!',
        ]),
      ),
    );
    expect(r.shop, 'RESTORAN ALI MAJU');
    expect(r.items, const [
      ReadItem(name: 'Nasi Lemak Ayam', priceSen: 1200, qty: 3),
      ReadItem(name: 'Ice Lemon Tea', priceSen: 1000, qty: 2),
      ReadItem(name: 'Roti Canai', priceSen: 200, qty: 2),
      ReadItem(name: 'Teh Tarik', priceSen: 300, qty: 2),
      ReadItem(name: 'Maggi Goreng', priceSen: 900, qty: 1),
    ]);
    expect(r.subtotalSen, 7500);
    expect(r.itemsSen, 7500);
    expect(r.subtotalMatches, isTrue);
    expect(r.serviceSen, 750);
    expect(r.sstSen, 495);
    expect(r.totalSen, 8745);
  });

  test('unit price and line total: "2 @ 3.50 7.00"', () {
    final r = parseReceipt(['Kopi O  2 @ 3.50  7.00', 'Total 7.00']);
    expect(r.items, const [ReadItem(name: 'Kopi O', priceSen: 350, qty: 2)]);
  });

  test('a line total that does not divide stays one line, no sen lost', () {
    final r = parseReceipt(['3 Kuih  5.00', 'Total 5.00']);
    expect(r.items, const [ReadItem(name: 'Kuih', priceSen: 500, qty: 1)]);
    expect(r.itemsSen, 500);
  });

  test('"Total incl. SST" is the total; rounding is kept apart', () {
    final r = parseReceipt([
      'Char Kuey Teow 9.90',
      'Service Tax 6% 0.59',
      'Rounding Adj -0.04',
      'Total (incl. SST) 10.45',
    ]);
    expect(r.sstSen, 59);
    expect(r.roundingSen, -4);
    expect(r.totalSen, 1045);
    expect(r.items.single.priceSen, 990);
  });

  test('payment and change lines never become items', () {
    final r = parseReceipt([
      'Nasi Ayam 8.50',
      'Total 8.50',
      'DuitNow QR 8.50',
      'Balance 0.00',
      'Multiple Choice 1.00', // after the total: ignored
    ]);
    expect(r.items.map((i) => i.name), ['Nasi Ayam']);
  });

  test('"Multiple" is not a tip: whole words only', () {
    final r = parseReceipt(['Multiple Grain Bread 4.20', 'Total 4.20']);
    expect(r.items.single.name, 'Multiple Grain Bread');
  });

  test('tax codes after the amount and stray symbols are cleaned', () {
    final r = parseReceipt(['* Milo Ais  -  4.50 SR', 'Total 4.50']);
    expect(
      r.items.single,
      const ReadItem(name: 'Milo Ais', priceSen: 450, qty: 1),
    );
  });

  test('nothing readable: no items', () {
    final r = parseReceipt(['blurry', '###', 'Tel 03-1234']);
    expect(r.items, isEmpty);
    expect(r.totalSen, isNull);
  });

  test('a subtotal that differs from the items is reported', () {
    final r = parseReceipt(['Nasi 10.00', 'Sub Total 12.00', 'Total 12.00']);
    expect(r.subtotalMatches, isFalse);
  });
}
