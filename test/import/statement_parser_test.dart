import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:share2_money/import/pdf_lines.dart';
import 'package:share2_money/import/read_statement.dart';
import 'package:share2_money/import/statement_parser.dart';
import 'package:share2_money/money/dates.dart';

// Expected rows come from running the old HTML app's heurParse and csvParse
// on the same text in Node (amounts there are sen too).
List<String> show(List<ParsedTx> txs) => [for (final t in txs) '$t'];

void main() {
  group('parseAmount', () {
    test('reads sen from text without doubles', () {
      expect(parseAmount('1,234.56')!.sen, 123456);
      expect(parseAmount('RM 0.10')!.sen, 10);
      expect(parseAmount('45.00 DR')!.negative, isTrue);
      expect(parseAmount('12.50-')!.negative, isTrue);
      expect(parseAmount('3,200.00+')!.positive, isTrue);
      expect(parseAmount('50.00 CR')!.positive, isTrue);
      expect(parseAmount('-RM12.30')!.negative, isTrue);
      expect(parseAmount('+RM100.00')!.positive, isTrue);
      expect(parseAmount('abc'), isNull);
    });
  });

  group('parseDateText', () {
    test('the date styles banks use', () {
      expect(parseDateText('2026-12-05 x', 2020)!.$1, day(2026, 12, 5));
      expect(parseDateText('05/12/26 x', 2020)!.$1, day(2026, 12, 5));
      expect(parseDateText('5 Dec 2026', 2020)!.$1, day(2026, 12, 5));
      expect(parseDateText('8-Nov-26 MYDIN', 2020)!.$1, day(2026, 11, 8));
      expect(parseDateText('12 Nov INTEREST', 2026)!.$1, day(2026, 11, 12));
      expect(parseDateText('05/12 x', 2025)!.$1, day(2025, 12, 5));
      expect(parseDateText('31/02/2026', 2026), isNull);
      expect(parseDateText('Page 1 of 2', 2026), isNull);
    });

    test('year most printed wins; a tie goes to the earlier year', () {
      expect(guessYear(['2025 2026 2026'], 2000), 2026);
      expect(guessYear(['2026 2025'], 2000), 2025);
      expect(guessYear(['no year'], 2031), 2031);
    });
  });

  group('PDF statement lines (same as HTML)', () {
    test('Maybank style: +/- marks, wrapped lines, balance, skip rows', () {
      final lines = [
        'MAYBANK ISLAMIC STATEMENT',
        'Statement date 31/10/2026',
        '01/10/26 BEGINNING BALANCE 1,250.00',
        '02/10/26 TRANSFER FROM A/C SALARY ABC SDN BHD 3,200.00+ 4,450.00',
        '03/10/26 SALE DEBIT 12.50- 4,437.50',
        'GRABFOOD KL',
        '05/10/26 IBG PAYMENT TNB 145.30 4,292.20',
        '07/10/26 CASH DEPOSIT 200.00 4,492.20',
        'Page 1 of 2',
        '09/10/26 DUITNOW QR 8.90- 4,483.30',
        '31/10/26 ENDING BALANCE 4,483.30',
      ];
      expect(show(parseStatementLines(lines, fallbackYear: 2000)), [
        '2026-10-02|TRANSFER FROM A/C SALARY ABC SDN BHD|320000|in',
        '2026-10-03|SALE DEBIT GRABFOOD KL|1250|out',
        '2026-10-05|IBG PAYMENT TNB|14530|out',
        '2026-10-07|CASH DEPOSIT|20000|in',
        '2026-10-09|DUITNOW QR|890|out',
      ]);
    });

    test('CIMB style: CR/DR and words', () {
      final lines = [
        'CIMB Bank Statement 2026',
        '5 Nov 2026 Opening Balance 500.00',
        '6 Nov 2026 SHOPEE PAY RM 35.90 DR 464.10',
        '7 Nov TNG RELOAD FROM CARD 50.00 CR 514.10',
        '8-Nov-26 MYDIN SUPERMARKET 1,021.45 507.35',
        '12 Nov INTEREST 0.12 507.47',
        'Total Debit 1,057.35',
      ];
      expect(show(parseStatementLines(lines, fallbackYear: 2000)), [
        '2026-11-06|SHOPEE PAY|3590|out',
        '2026-11-07|TNG RELOAD FROM CARD|5000|in',
        '2026-11-08|MYDIN SUPERMARKET|102145|out',
        '2026-11-12|INTEREST|12|in',
      ]);
    });

    test('e-wallet signs before RM (better than HTML: no stray sign)', () {
      final lines = [
        'Transaction History',
        '2026-12-01 Payment to 99 Speedmart -RM12.30',
        '2026-12-02 Reload from bank +RM100.00',
        '2026-12-03 DuitNow transfer received RM45.00',
        '2026-12-04 Payment to Kedai Runcit RM 7.50',
      ];
      expect(show(parseStatementLines(lines, fallbackYear: 2000)), [
        '2026-12-01|Payment to 99 Speedmart|1230|out',
        '2026-12-02|Reload from bank|10000|in',
        '2026-12-03|DuitNow transfer received|4500|in',
        '2026-12-04|Payment to Kedai Runcit|750|out',
      ]);
    });
  });

  group('CSV (same as HTML)', () {
    test('header with debit and credit, quoted commas, skip rows', () {
      const csv =
          'Date,Description,Debit,Credit,Balance\n'
          '01/12/2026,"GRAB, RIDE",15.00,,985.00\n'
          '02/12/2026,SALARY DEC,,"3,000.00",3985.00\n'
          '03/12/2026,Opening balance,,,3985.00\n'
          '04/12/2026,PETRONAS,60.50,,3924.50\n';
      expect(show(parseCsv(csv, fallbackYear: 2000)), [
        '2026-12-01|GRAB, RIDE|1500|out',
        '2026-12-02|SALARY DEC|300000|in',
        '2026-12-04|PETRONAS|6050|out',
      ]);
    });

    test('BM header, semicolons, one amount column', () {
      const csv =
          'Tarikh;Keterangan;Amaun\n'
          '05-12-2026;Bayaran TNB;-88.20\n'
          '06-12-2026;Gaji;2500.00\n'
          '07-12-2026;Refund Shopee;12.00\n'
          '08-12-2026;Kedai;45.00 DR\n';
      expect(show(parseCsv(csv, fallbackYear: 2000)), [
        '2026-12-05|Bayaran TNB|8820|out',
        '2026-12-06|Gaji|250000|in',
        '2026-12-07|Refund Shopee|1200|in',
        '2026-12-08|Kedai|4500|out',
      ]);
    });

    test('no header row, Windows line ends', () {
      const csv =
          '2026-12-01,Tealive,9.90\r\n2026-12-02,Transfer from Ali,50.00\r\n';
      expect(show(parseCsv(csv, fallbackYear: 2000)), [
        '2026-12-01|Tealive|990|out',
        '2026-12-02|Transfer from Ali|5000|in',
      ]);
    });

    test('tabs, quotes inside a field, missing year', () {
      const csv =
          'Date\tMerchant\tAmount\n1 Dec 2026\tGrab "Food"\t23.40\n2 Dec\tBoost cashback\t1.20+\n';
      expect(show(parseCsv(csv, fallbackYear: 2000)), [
        '2026-12-01|Grab Food|2340|out',
        '2026-12-02|Boost cashback|120|in',
      ]);
    });

    test('no date column gives nothing', () {
      expect(parseCsv('a,b\nc,d\n', fallbackYear: 2026), isEmpty);
    });
  });

  test('PDF pieces become lines top to bottom, left to right', () {
    final lines = linesFromPieces(const [
      TextPiece('12.50', 300, 700),
      TextPiece('03/10/26', 20, 701.5),
      TextPiece('SALE  DEBIT', 80, 699),
      TextPiece('Header', 20, 760),
      TextPiece(' ', 50, 760),
    ]);
    expect(lines, ['Header', '03/10/26 SALE DEBIT 12.50']);
  });

  group('amounts the HTML misread (fixed)', () {
    test('RM1,000 and more without commas keep every digit', () {
      final rows = parseStatementLines([
        '05/12/26 SALARY 12345.67',
        '06/12/26 TRANSFER TO AMIN 1000.00',
        '07/12/26 KEDAI RUNCIT 1500.00 10845.67',
      ], fallbackYear: 2026);
      expect(show(rows), [
        '2026-12-05|SALARY|1234567|in',
        // HTML read "000.00" here, so the row was dropped.
        '2026-12-06|TRANSFER TO AMIN|100000|out',
        '2026-12-07|KEDAI RUNCIT|150000|out',
      ]);
    });

    test('lowercase rm is cut from the description', () {
      expect(
        show(
          parseStatementLines(['2026-12-01 Kopi rm 5.50'], fallbackYear: 2026),
        ),
        ['2026-12-01|Kopi|550|out'],
      );
    });

    test('a date inside the line is not an amount', () {
      expect(
        show(
          parseStatementLines([
            '01/12/26 IBG REF 05.12.26 TNB 145.30',
          ], fallbackYear: 2026),
        ),
        ['2026-12-01|IBG REF 05.12.26 TNB|14530|out'],
      );
    });

    test('a broken number is skipped, not cut in half', () {
      expect(
        parseStatementLines(['01/12/26 ODD 12,3456.78'], fallbackYear: 2026),
        isEmpty,
      );
    });
  });

  group('readStatement', () {
    Uint8List bytes(String s) => Uint8List.fromList(utf8.encode(s));
    Future<List<String>> noPdf(Uint8List b, {String? password}) async =>
        throw StateError('not a PDF');

    test('CSV with a byte-order mark', () async {
      final rows = await readStatement(
        'dec.CSV',
        bytes('\uFEFFDate,Description,Amount\n2026-12-01,Tealive,-9.90\n'),
        readPdf: noPdf,
        fallbackYear: 2026,
      );
      expect(show(rows), ['2026-12-01|Tealive|990|out']);
    });

    test('other file types are refused', () async {
      await expectLater(
        readStatement(
          'photo.jpg',
          bytes('x'),
          readPdf: noPdf,
          fallbackYear: 2026,
        ),
        throwsA(
          isA<StatementProblem>().having(
            (p) => p.kind,
            'kind',
            StatementProblemKind.wrongType,
          ),
        ),
      );
    });

    test('a PDF with no text is a scanned picture', () async {
      await expectLater(
        readStatement(
          'scan.pdf',
          bytes('x'),
          readPdf: (b, {password}) async => const ['Page 1'],
          fallbackYear: 2026,
        ),
        throwsA(
          isA<StatementProblem>().having(
            (p) => p.kind,
            'kind',
            StatementProblemKind.scanned,
          ),
        ),
      );
    });

    test('text but no rows: nothing found', () async {
      await expectLater(
        readStatement(
          'dec.pdf',
          bytes('x'),
          readPdf: (b, {password}) async => [
            'This statement has plenty of words in it but no transactions at all.',
          ],
          fallbackYear: 2026,
        ),
        throwsA(
          isA<StatementProblem>().having(
            (p) => p.kind,
            'kind',
            StatementProblemKind.nothingFound,
          ),
        ),
      );
    });

    test('the password goes to the PDF reader', () async {
      String? seen;
      final rows = await readStatement(
        'dec.pdf',
        bytes('x'),
        readPdf: (b, {password}) async {
          seen = password;
          return ['03/12/26 SALE DEBIT 12.50- 4,437.50'];
        },
        fallbackYear: 2026,
        password: 'S3cret',
      );
      expect(seen, 'S3cret');
      expect(rows, hasLength(1));
    });
  });
}
