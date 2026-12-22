import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/import/ocr.dart';
import 'package:share2_money/import/receipt_parser.dart';

void main() {
  group('rowsOf', () {
    test('a name and its price read as separate pieces make one row', () {
      final rows = rowsOf(const [
        OcrLine('RESTORAN ALI MAJU', 100, 10, 500, 40),
        OcrLine('5.00', 600, 102, 680, 130),
        OcrLine('2 Teh Tarik', 40, 100, 300, 128),
        OcrLine('Roti Canai', 40, 140, 260, 168),
        OcrLine('2.00', 600, 143, 680, 171),
      ]);
      expect(rows, [
        'RESTORAN ALI MAJU',
        '2 Teh Tarik  5.00',
        'Roti Canai  2.00',
      ]);
    });

    test('a slightly tilted photo still pairs each price with its name', () {
      final rows = rowsOf(const [
        OcrLine('Nasi Lemak', 40, 100, 240, 130),
        OcrLine('8.50', 600, 110, 680, 140),
        OcrLine('Milo Ais', 40, 140, 200, 170),
        OcrLine('4.00', 600, 150, 680, 180),
      ]);
      expect(rows, ['Nasi Lemak  8.50', 'Milo Ais  4.00']);
    });

    test('two pieces in the same place are two rows, not one', () {
      final rows = rowsOf(const [
        OcrLine('Teh O Ais', 40, 100, 240, 130),
        OcrLine('Kopi O', 40, 112, 200, 142),
      ]);
      expect(rows, ['Teh O Ais', 'Kopi O']);
    });
  });

  test('a mamak receipt with service charge, SST and rounding', () {
    final r = parseReceipt(const [
      'RESTORAN ALI MAJU SDN BHD',
      'No 12, Jalan SS2/24, Petaling Jaya',
      'Tel: 03-7876 1234',
      'SST ID: W10-1808-31000123',
      'Date: 17/12/2026   Time: 19:45',
      'Table 12   Pax 4',
      'Qty  Item  Amount',
      '3 Nasi Lemak Ayam  36.00',
      '2 Ice Lemon Tea  20.00',
      '2 Roti Canai  4.00',
      '2 Teh Tarik  6.00',
      '1 Maggi Goreng  9.00',
      'Subtotal  75.00',
      'Service Charge 10%  7.50',
      'SST 6%  4.95',
      'Rounding Adj  -0.05',
      'TOTAL  87.40',
      'Cash  100.00',
      'Change  12.60',
      'Thank you! Please come again',
    ]);
    expect(r.shop, 'RESTORAN ALI MAJU SDN BHD');
    expect(r.items, const [
      ScannedItem('Nasi Lemak Ayam', 3, 3600),
      ScannedItem('Ice Lemon Tea', 2, 2000),
      ScannedItem('Roti Canai', 2, 400),
      ScannedItem('Teh Tarik', 2, 600),
      ScannedItem('Maggi Goreng', 1, 900),
    ]);
    expect(r.itemsSen, 7500);
    expect(r.subtotalSen, 7500);
    expect((r.serviceSen, r.sstSen, r.roundingSen), (750, 495, -5));
    expect(r.totalSen, 8740);
    expect(r.totalBeforeRounding, 8745);
    expect(r.itemsSen + r.serviceSen + r.sstSen, r.totalBeforeRounding);
    expect(r.unread, isEmpty);
  });

  test('quantity and unit price after the name, tax codes after prices', () {
    final r = parseReceipt(const [
      'KEDAI KOPI HENG',
      'Teh C Peng 2 x 2.80  5.60 SR',
      'Kaya Toast  2  3.50  7.00 SR',
      'Half Boiled Eggs x2  6.00 SR',
      'Kopi O  2.20  2.20 SR',
      'Total Excl. SST  20.80',
      'Service Tax 8%  1.66',
      'Total Incl. SST  22.46',
    ]);
    expect(r.items, const [
      ScannedItem('Teh C Peng', 2, 560),
      ScannedItem('Kaya Toast', 2, 700),
      ScannedItem('Half Boiled Eggs', 2, 600),
      ScannedItem('Kopi O', 1, 220),
    ]);
    expect(r.subtotalSen, 2080);
    expect(r.sstSen, 166);
    expect(r.serviceSen, 0);
    expect(r.totalSen, 2246);
  });

  test('a long name with its price on the next row', () {
    final r = parseReceipt(const [
      'WARUNG SELERA',
      'Nasi Goreng Kampung Special Telur Mata',
      '1 x 12.90  12.90',
      'Total  12.90',
    ]);
    expect(r.items, const [
      ScannedItem('Nasi Goreng Kampung Special Telur Mata', 1, 1290),
    ]);
  });

  test('OCR slips in prices: O for 0, l for 1, a space in the price', () {
    final r = parseReceipt(const [
      'GERAI MAK JAH',
      'Mee Goreng  6.5O',
      'Teh Ais  2.l0',
      'Air Kosong  1. 00',
      'Jumlah  10.10',
    ]);
    expect(r.items.map((i) => i.lineSen), [650, 210, 100]);
    expect(r.totalSen, 1010);
  });

  test('prices with RM, commas for thousands and a comma for the point', () {
    final r = parseReceipt(const [
      'SEAFOOD HOUSE',
      '1 Ikan Bakar Jumbo  RM 1,250.00',
      '1 Sotong Goreng  RM45,50',
      'Grand Total  RM1,295.50',
    ]);
    expect(r.items, const [
      ScannedItem('Ikan Bakar Jumbo', 1, 125000),
      ScannedItem('Sotong Goreng', 1, 4550),
    ]);
    expect(r.totalSen, 129550);
  });

  test('a discount is not an item; it is listed for the seller to check', () {
    final r = parseReceipt(const [
      'CAFE BAIK',
      'Latte  12.00',
      'Member Discount  -1.20',
      'Promo 10%  1.20-',
      'Total  9.60',
    ]);
    expect(r.items, const [ScannedItem('Latte', 1, 1200)]);
    expect(r.unread, ['Member Discount -1.20', 'Promo 10% 1.20-']);
  });

  test('dates, times and item codes are not prices or quantities', () {
    final r = parseReceipt(const [
      'KEDAI MAKAN',
      'Date 17.12.2026',
      'Time 7.45pm',
      '10023 Chicken Rice  7.50',
      '120 Sirap Bandung  3.00',
      'Total  10.50',
    ]);
    expect(r.items, const [
      ScannedItem('Chicken Rice', 1, 750),
      ScannedItem('Sirap Bandung', 1, 300),
    ]);
  });

  test('free items and rows after the total are left out', () {
    final r = parseReceipt(const [
      'KEDAI',
      'Nasi Kandar  11.00',
      'Kuah Campur  0.00',
      'Total  11.00',
      'Visa  11.00',
      'Thank you  5.00',
    ]);
    expect(r.items, const [ScannedItem('Nasi Kandar', 1, 1100)]);
  });

  test('nothing that looks like a receipt gives no items', () {
    final r = parseReceipt(const ['Hello', 'This is a cat']);
    expect(r.items, isEmpty);
    expect(r.totalSen, isNull);
  });
}
