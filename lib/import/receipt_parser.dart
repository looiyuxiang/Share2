/// Reads a restaurant or shop receipt from the text the phone's own text
/// reader (ML Kit) found in a photo. Free and on the phone: no AI service.
///
/// The reader gives lines of text with where each sits on the photo. A
/// receipt row is often read as two pieces (the name on the left, the price
/// on the right), so pieces at the same height are joined into one row
/// first. Then each row is sorted into an item, a charge, the total, or
/// something to skip (address, date, payment, change).
///
/// Money is integer sen throughout. Every amount found is kept exactly as
/// printed; nothing is rounded or guessed. The seller checks the list
/// before tapping, and the printed total is compared with the worked-out
/// bill.
library;

/// One piece of text on the photo, with its box in pixels.
class ReceiptPiece {
  const ReceiptPiece(
    this.text, {
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });
  final String text;
  final double left;
  final double top;
  final double right;
  final double bottom;

  double get midY => (top + bottom) / 2;
  double get height => bottom - top;
}

class ReadItem {
  const ReadItem({
    required this.name,
    required this.priceSen,
    required this.qty,
  });
  final String name;

  /// Price of one unit.
  final int priceSen;
  final int qty;

  int get totalSen => priceSen * qty;

  @override
  bool operator ==(Object other) =>
      other is ReadItem &&
      other.name == name &&
      other.priceSen == priceSen &&
      other.qty == qty;

  @override
  int get hashCode => Object.hash(name, priceSen, qty);

  @override
  String toString() => 'ReadItem($name, $priceSen × $qty)';
}

class ReceiptRead {
  const ReceiptRead({
    this.shop = '',
    this.items = const [],
    this.subtotalSen,
    this.serviceSen = 0,
    this.sstSen = 0,
    this.roundingSen = 0,
    this.totalSen,
  });
  final String shop;
  final List<ReadItem> items;
  final int? subtotalSen;
  final int serviceSen;
  final int sstSen;

  /// Rounding adjustment (can be negative). Part of the printed total.
  final int roundingSen;
  final int? totalSen;

  int get itemsSen => items.fold(0, (a, i) => a + i.totalSen);

  /// The printed subtotal, if any, matches the items read.
  bool get subtotalMatches => subtotalSen == null || subtotalSen == itemsSen;
}

/// Pieces at the same height, left to right, joined with two spaces.
List<String> rowsOf(List<ReceiptPiece> pieces) {
  final sorted = [...pieces]..sort((a, b) => a.midY.compareTo(b.midY));
  final rows = <List<ReceiptPiece>>[];
  for (final p in sorted) {
    final last = rows.isEmpty ? null : rows.last;
    if (last != null) {
      final ref = last.first;
      final tol = (ref.height < p.height ? ref.height : p.height) * 0.6;
      if ((p.midY - ref.midY).abs() <= tol) {
        last.add(p);
        continue;
      }
    }
    rows.add([p]);
  }
  return [
    for (final r in rows)
      (r..sort((a, b) => a.left.compareTo(b.left)))
          .map((p) => p.text.trim())
          .join('  '),
  ];
}

// An amount: 12.00, 1,234.50, RM12.00, -0.02. Two decimals, always: a
// number without them (a table number, a quantity) is never money. Some
// printers use a comma for the decimals (12,00).
final _amount = RegExp(
  r'(?<![\d.,])(-|−)?\s?(?:RM\s?)?(\d{1,3}(?:,\d{3})+|\d+)[.,](\d{2})(?![\d])',
  caseSensitive: false,
);

/// Every amount in [row], in sen, left to right.
List<int> amountsIn(String row) => [
  for (final m in _amount.allMatches(row))
    (m.group(1) == null ? 1 : -1) *
        (int.parse(m.group(2)!.replaceAll(',', '')) * 100 +
            int.parse(m.group(3)!)),
];

enum _Kind { item, subtotal, service, sst, rounding, total, skip }

final _wordRes = <String, RegExp>{};

/// [low] has one of [words] as a whole word ("tip" is not in "multiple").
bool _has(String low, List<String> words) => words.any(
  (w) => _wordRes
      .putIfAbsent(w, () => RegExp('(?<![a-z])${RegExp.escape(w)}(?![a-z])'))
      .hasMatch(low),
);

_Kind _kindOf(String low) {
  if (_has(low, ['sub total', 'subtotal', 'sub-total', 'jumlah kecil'])) {
    return _Kind.subtotal;
  }
  // "Total (incl. SST)" is the total, not the tax.
  if (RegExp(r'^(grand |net )?(total|jumlah)\b').hasMatch(low)) {
    return _Kind.total;
  }
  if (_has(low, ['service tax', 'sst', 'gst', 'cukai', 'tax'])) {
    return _Kind.sst;
  }
  if (_has(low, [
    'service charge',
    'svc',
    'serv chg',
    'serv. chg',
    's/c',
    'caj perkhidmatan',
    'service',
  ])) {
    return _Kind.service;
  }
  if (_has(low, ['rounding', 'round adj', 'pengenapan', 'bundar'])) {
    return _Kind.rounding;
  }
  if (_has(low, [
    'cash',
    'tunai',
    'change',
    'baki',
    'balance',
    'paid',
    'tendered',
    'visa',
    'master',
    'mastercard',
    'debit',
    'credit',
    'card',
    'duitnow',
    'tng',
    'touch n go',
    'ewallet',
    'e-wallet',
    'grabpay',
    'boost',
    'qr pay',
    'payment',
    'bayaran',
    'deposit',
    'tip',
  ])) {
    return _Kind.skip;
  }
  if (_has(low, [
    'grand total',
    'net total',
    'total',
    'jumlah',
    'amount due',
    'amt due',
    'to pay',
  ])) {
    return _Kind.total;
  }
  if (_has(low, [
    'tel',
    'phone',
    'invoice',
    'receipt',
    'resit',
    'bill no',
    'table',
    'meja',
    'cashier',
    'date',
    'time',
    'pax',
    'gst id',
    'sst id',
    'sst no',
    'reg no',
    'thank',
    'terima kasih',
    'discount',
    'diskaun',
    'qty',
    'item',
  ])) {
    return _Kind.skip;
  }
  return _Kind.item;
}

// Quantity written before the name: "2 Nasi Lemak", "2x Nasi", "2 X Nasi".
final _qtyFront = RegExp(r'^\s*(\d{1,2})\s*[xX×]?\s+(?=\D)');
// Or after it: "Nasi Lemak x2", "Teh Tarik  X 2".
final _qtyBack = RegExp(r'\s[xX×]\s?(\d{1,2})\s*$');
// Tax codes some printers put after the amount: SR, ZR, S, T, E.
final _taxCode = RegExp(r'\s+(SR|ZR|S|T|E|Z)\s*$');

ReadItem? _item(String row, List<int> amounts) {
  if (amounts.isEmpty || amounts.last <= 0) return null;
  // The name is the text before the first amount.
  var name = row.substring(0, _amount.firstMatch(row)!.start);
  name = name
      .replaceAll(_taxCode, '')
      .replaceAll(RegExp(r'[\s\-*.#:@]+$'), '')
      .trim();
  var qty = 1;
  final front = _qtyFront.firstMatch(name);
  if (front != null) {
    qty = int.parse(front.group(1)!);
    name = name.substring(front.end);
  } else {
    final back = _qtyBack.firstMatch(name);
    if (back != null) {
      qty = int.parse(back.group(1)!);
      name = name.substring(0, back.start);
    } else {
      // "Teh Tarik  2  6.00": a lone small number just before the price.
      final lone = RegExp(r'\s(\d{1,2})\s*$').firstMatch(name);
      if (lone != null) {
        qty = int.parse(lone.group(1)!);
        name = name.substring(0, lone.start);
      }
    }
  }
  name = name
      .replaceAll(RegExp(r'^[\s\-*.#:]+|[\s\-*.#:@]+$'), '')
      .replaceAll(RegExp(r'\s{2,}'), ' ')
      .trim();
  if (name.isEmpty || !RegExp('[A-Za-z]').hasMatch(name)) return null;
  if (qty < 1) qty = 1;
  final lineTotal = amounts.last;
  // "2 @ 12.00 24.00" or "Nasi 12.00 2 24.00": a unit price and a line
  // total. Trust them when they agree.
  if (amounts.length >= 2) {
    final unit = amounts[amounts.length - 2];
    if (unit > 0 && lineTotal % unit == 0 && lineTotal ~/ unit <= 99) {
      final q = lineTotal ~/ unit;
      if (q >= 1) {
        return ReadItem(name: _short(name), priceSen: unit, qty: q);
      }
    }
  }
  // Only a line total: split it into units only when it divides exactly,
  // so no sen is lost or made up.
  if (qty > 1 && lineTotal % qty == 0) {
    return ReadItem(name: _short(name), priceSen: lineTotal ~/ qty, qty: qty);
  }
  return ReadItem(name: _short(name), priceSen: lineTotal, qty: 1);
}

String _short(String s) => s.length <= 40 ? s : s.substring(0, 40).trim();

/// Reads [rows] (top to bottom). Items stop at the first subtotal or
/// total line, so payment lines below never become items.
ReceiptRead parseReceipt(List<String> rows) {
  var shop = '';
  final items = <ReadItem>[];
  int? subtotal, total;
  var service = 0, sst = 0, rounding = 0;
  var itemsDone = false;

  for (final raw in rows) {
    final row = raw.trim();
    if (row.isEmpty) continue;
    final low = row.toLowerCase();
    final amounts = amountsIn(row);
    if (amounts.isEmpty) {
      // The first wordy line with no money is usually the shop's name.
      if (shop.isEmpty &&
          items.isEmpty &&
          RegExp('[A-Za-z]{3}').hasMatch(row) &&
          _kindOf(low) == _Kind.item) {
        shop = _short(row);
      }
      continue;
    }
    final last = amounts.last;
    switch (_kindOf(low)) {
      case _Kind.subtotal:
        subtotal ??= last;
        itemsDone = true;
      case _Kind.service:
        if (itemsDone || items.isNotEmpty) service += last;
        itemsDone = true;
      case _Kind.sst:
        if (itemsDone || items.isNotEmpty) sst += last;
        itemsDone = true;
      case _Kind.rounding:
        rounding += last;
        itemsDone = true;
      case _Kind.total:
        // The first total wins; "Total qty 5" has no decimals, so it never
        // gets here.
        total ??= last;
        itemsDone = true;
      case _Kind.skip:
        break;
      case _Kind.item:
        if (itemsDone) break;
        final it = _item(row, amounts);
        if (it != null) items.add(it);
    }
  }
  return ReceiptRead(
    shop: shop,
    items: items,
    subtotalSen: subtotal,
    serviceSen: service,
    sstSen: sst,
    roundingSen: rounding,
    totalSen: total,
  );
}
