import '../features/stall/stall_book.dart';
import '../money/categories.dart';
import '../money/dates.dart';
import 'database.dart';
import 'money_repo.dart';

/// Plain amounts for spreadsheets: 1234.50, -12.00. No RM, no commas.
String csvAmount(int sen) {
  final neg = sen < 0;
  final abs = neg ? -sen : sen;
  return '${neg ? '-' : ''}${abs ~/ 100}.${(abs % 100).toString().padLeft(2, '0')}';
}

/// One CSV cell. Text that a spreadsheet would run as a formula
/// (=, +, -, @) gets a ' in front.
String csvCell(Object? v) {
  if (v is int) return '$v';
  var s = '${v ?? ''}';
  if (s.isNotEmpty && '=+-@\t\r'.contains(s[0])) s = "'$s";
  if (s.contains(RegExp('[",\n\r]'))) s = '"${s.replaceAll('"', '""')}"';
  return s;
}

/// [amountColumns]: columns already worked out by [csvAmount], kept as is.
String _csv(
  List<String> header,
  List<List<Object?>> rows, {
  Set<int> amountColumns = const {},
}) => [
  header.map(csvCell).join(','),
  for (final r in rows)
    [
      for (var i = 0; i < r.length; i++)
        amountColumns.contains(i) ? '${r[i]}' : csvCell(r[i]),
    ].join(','),
].map((l) => '$l\r\n').join();

/// Every saved transaction, oldest first.
String transactionsCsv(List<SavedTx> txs) => _csv(
  const [
    'Date',
    'Description',
    'Money in (RM)',
    'Money out (RM)',
    'Category',
    'Bank',
    'Counted in totals',
  ],
  [
    for (final s in txs)
      [
        nightKey(s.tx.date),
        s.tx.description,
        s.tx.dir == Direction.moneyIn ? csvAmount(s.tx.sen) : '',
        s.tx.dir == Direction.moneyOut ? csvAmount(s.tx.sen) : '',
        s.tx.category.label,
        s.bank,
        s.isStall ? 'No (stall)' : (s.tx.counts ? 'Yes' : 'No'),
      ],
  ],
  amountColumns: {2, 3},
);

/// Every night with a stall, QR money, stock or a rest-day mark, oldest
/// first, with the same numbers as the night's working.
String stallNightsCsv(StallBook book) {
  final days = book.nights.keys.toList()..sort();
  return _csv(
    const [
      'Night',
      'Places',
      'Sold',
      'Cash sales (RM)',
      'QR in (RM)',
      'Stall fees (RM)',
      'Supplies paid in cash (RM)',
      'Paid by QR (RM)',
      'Stock used (RM)',
      'Costs (RM)',
      'Untung (RM)',
      'Not selling',
    ],
    [
      for (final (d, n) in [for (final d in days) (d, book.nights[d]!)])
        [
          nightKey(d),
          [
            for (final s in book.rows[d] ?? const <Stall>[])
              book.snap.place(s.placeId)?.name ?? '',
          ].where((p) => p.isNotEmpty).join(' + '),
          n.sold,
          csvAmount(n.cashSales),
          csvAmount(n.qrIn),
          csvAmount(n.fees),
          csvAmount(n.cashForSupplies),
          csvAmount(n.qrOut),
          csvAmount(n.stockSen),
          csvAmount(n.costs),
          csvAmount(n.profit),
          n.resting ? 'Yes' : '',
        ],
    ],
    amountColumns: {3, 4, 5, 6, 7, 8, 9, 10},
  );
}
