/// Reads a restaurant receipt, as rows of text from a photo, into items,
/// service charge, SST and total. Amounts go straight into sen.
///
/// Written for the common Malaysian layouts (name left, price right; a
/// quantity before the name or "2 x 2.50" after it; Service Charge, SST,
/// Rounding, Total). The seller checks every line before the bill is saved.
/// TO TUNE with real receipt photos: see PROGRESS.md.
library;

class ScannedItem {
  const ScannedItem(this.name, this.qty, this.lineSen);
  final String name;
  final int qty;

  /// The amount printed for the whole line (all units).
  final int lineSen;

  @override
  bool operator ==(Object other) =>
      other is ScannedItem &&
      other.name == name &&
      other.qty == qty &&
      other.lineSen == lineSen;

  @override
  int get hashCode => Object.hash(name, qty, lineSen);

  @override
  String toString() => '$qty× $name $lineSen';
}

class ReceiptScan {
  const ReceiptScan({
    this.shop = '',
    this.items = const [],
    this.subtotalSen,
    this.serviceSen = 0,
    this.sstSen = 0,
    this.roundingSen = 0,
    this.totalSen,
    this.unread = const [],
  });
  final String shop;
  final List<ScannedItem> items;
  final int? subtotalSen;
  final int serviceSen;
  final int sstSen;

  /// Rounding to 5 sen, as printed: + or −.
  final int roundingSen;
  final int? totalSen;

  /// Rows with an amount that were not read as an item or a charge, such as
  /// a discount. Shown to the seller to check.
  final List<String> unread;

  int get itemsSen => items.fold(0, (a, i) => a + i.lineSen);

  /// The printed total before rounding: what the items and charges add up
  /// to, since a split bill has no rounding.
  int? get totalBeforeRounding =>
      totalSen == null ? null : totalSen! - roundingSen;
}

// An amount at the end of a row, maybe with a tax code after it ("5.00 SR").
// Not part of a date (17.12.2026) or a time (7.45pm is caught as a header).
final _endAmount = RegExp(
  r'(-)?\s?(?:RM\s?)?(?<![\d.,/:])(\d{1,3}(?:,\d{3})+|\d+)[.,](\d{2})'
  r'(?![\d]|[.,/:]\d)\s*(-)?\s*(?:[A-Za-z]{1,2}\b|\*)?\s*$',
  caseSensitive: false,
);

RegExp _words(String w) => RegExp('\\b(?:$w)\\b', caseSensitive: false);

final _subtotal = _words(
  r'sub\s*-?\s*total|total\s*(?:excl?\.?|excluding|before|b4)|jumlah\s*kecil',
);
final _total = _words(
  r'grand\s*total|net+\s*total|total|jumlah(?:\s*besar)?|amount\s*due|'
  r'total\s*(?:due|payable|amount)',
);
final _sst = _words(
  r'sst|service\s*tax|sales\s*tax|gst|tax|cukai(?:\s*perkhidmatan)?',
);
final _service = _words(
  r'service(?:\s*(?:charge|chg|chrg|fee))?|svc(?:\s*chg)?|s/c|'
  r'caj\s*perkhidmatan',
);
final _rounding = _words(r'round(?:ing)?(?:\s*adj\w*)?|adj\w*|pengenapan');
final _payment = _words(
  r'cash|tunai|change|baki|tender(?:ed)?|paid|payment|bayar(?:an)?|visa|'
  r'master(?:card)?|card|debit|credit|kad|tng|touch\s*n\s*go|e-?wallet|'
  r'duitnow|grab\s*pay|boost|shopee\s*pay|balance|deposit|refund|points?|'
  r'member',
);
final _discount = _words(r'discount|diskaun|disc|voucher|promo|less');
final _header = _words(
  r'date|time|tarikh|masa|table|meja|pax|tel|phone|fax|invoice|inv|receipt|'
  r'resit|bill\s*no|order\s*no|cashier|juruwang|server|staff|counter|'
  r'reg(?:istration)?\s*no|sst\s*(?:id|no|reg)|gst\s*(?:id|no|reg)|'
  r'thank|terima\s*kasih|qty|items?\s*count',
);

final _letters = RegExp(r'[A-Za-z]');

String _normalise(String row) => row
    .replaceAll('\u2212', '-')
    // OCR often reads 0 as O and 1 as l or I inside prices: "5.0O", "1l.50".
    .replaceAllMapped(
      RegExp(r'(\d)[.,]([0-9OoIl])([0-9OoIl])(?![A-Za-z0-9])'),
      (m) => '${m[1]}.${_digit(m[2]!)}${_digit(m[3]!)}',
    )
    // "5. 00" and "5 .00"
    .replaceAllMapped(
      RegExp(r'(\d)\s?\.\s?(\d{2})\b'),
      (m) => '${m[1]}.${m[2]}',
    )
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

String _digit(String c) => switch (c) {
  'O' || 'o' => '0',
  'I' || 'l' => '1',
  _ => c,
};

int _sen(String whole, String cents) =>
    int.parse(whole.replaceAll(',', '')) * 100 + int.parse(cents);

int? _senOf(String s) {
  final m = RegExp(r'^(\d+)[.,](\d{2})$').firstMatch(s);
  return m == null ? null : _sen(m[1]!, m[2]!);
}

/// A name as printed, without item codes and stray marks.
String _cleanName(String s) {
  var t = s
      .replaceAll(RegExp(r'^[#*\-.:•·]+|[#*\-.:•·]+$'), '')
      .replaceFirst(RegExp(r'^[A-Z]{0,2}\d{3,}\s+'), '') // item code
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  if (RegExp(r'[A-Za-z]').allMatches(t).length < 2) t = '';
  return t;
}

({String name, int qty}) _nameAndQty(String label, int lineSen) {
  final l = label.trim();
  // "Teh Tarik 2 x 2.50", "2 @ 2.50" (name may be on the row above)
  var m = RegExp(
    r'^(.*?)\s*(\d{1,3})\s*[xX×@*]\s*(\d+[.,]\d{2})$',
  ).firstMatch(l);
  if (m != null) return (name: _cleanName(m[1]!), qty: int.parse(m[2]!));
  // "Teh Tarik  2  2.50": quantity and unit price columns
  m = RegExp(r'^(.*?)\s+(\d{1,3})\s+(\d+[.,]\d{2})$').firstMatch(l);
  if (m != null) {
    final qty = int.parse(m[2]!), unit = _senOf(m[3]!);
    if (qty > 0 && unit != null && qty * unit == lineSen) {
      return (name: _cleanName(m[1]!), qty: qty);
    }
  }
  // "Teh Tarik  2.50": a unit price column
  m = RegExp(r'^(.*?)\s+(\d+[.,]\d{2})$').firstMatch(l);
  if (m != null) {
    final unit = _senOf(m[2]!);
    if (unit != null && unit > 0 && lineSen % unit == 0) {
      return (name: _cleanName(m[1]!), qty: lineSen ~/ unit);
    }
    return (name: _cleanName(m[1]!), qty: 1);
  }
  // "2 Teh Tarik", "2x Teh Tarik". A bigger number is an item code.
  m = RegExp(r'^(\d{1,3})\s*[xX×]?\s+(.+)$').firstMatch(l);
  if (m != null) {
    final n = int.parse(m[1]!);
    if (n >= 1 && n <= 50) return (name: _cleanName(m[2]!), qty: n);
    return (name: _cleanName(m[2]!), qty: 1);
  }
  // "Teh Tarik x2", "Teh Tarik (2)"
  m = RegExp(r'^(.*?)\s*(?:[xX×]\s*(\d{1,2})|\((\d{1,2})\))$').firstMatch(l);
  if (m != null && _letters.hasMatch(m[1]!)) {
    final n = int.parse(m[2] ?? m[3]!);
    if (n >= 1) return (name: _cleanName(m[1]!), qty: n);
  }
  return (name: _cleanName(l), qty: 1);
}

ReceiptScan parseReceipt(List<String> rows) {
  var shop = '';
  final items = <ScannedItem>[];
  final unread = <String>[];
  int? subtotal, total;
  var service = 0, sst = 0, rounding = 0;
  String? pendingName;

  for (final raw in rows) {
    final row = _normalise(raw);
    if (row.isEmpty) continue;
    final m = _endAmount.firstMatch(row);
    final label = m == null ? row : row.substring(0, m.start).trim();

    if (m == null) {
      if (!_letters.hasMatch(row) || _header.hasMatch(row)) continue;
      if (shop.isEmpty && items.isEmpty && !_payment.hasMatch(row)) {
        shop = _cleanName(row);
      } else if (!_payment.hasMatch(row) &&
          !_total.hasMatch(row) &&
          !_sst.hasMatch(row) &&
          !_service.hasMatch(row)) {
        // Maybe a long name, with its price on the next row.
        pendingName = _cleanName(row);
      }
      continue;
    }

    final sen = _sen(m[2]!, m[3]!);
    final negative = m[1] != null || m[4] != null;

    if (_subtotal.hasMatch(label)) {
      subtotal ??= sen;
    } else if (_total.hasMatch(label)) {
      total ??= sen;
      // Everything after the total is about paying.
      break;
    } else if (_sst.hasMatch(label)) {
      sst += sen;
    } else if (_service.hasMatch(label)) {
      service += sen;
    } else if (_rounding.hasMatch(label)) {
      rounding += negative ? -sen : sen;
    } else if (negative || _discount.hasMatch(label)) {
      unread.add(row);
    } else if (_payment.hasMatch(label)) {
      // Paid before the total line: not an item.
    } else if (_header.hasMatch(label) &&
        !_letters.hasMatch(label.replaceAll(_header, ''))) {
      // "Time 7.45pm", "Table 12.00"
    } else if (sen > 0) {
      var (:name, :qty) = _nameAndQty(label, sen);
      if (name.isEmpty && pendingName != null && pendingName.isNotEmpty) {
        name = pendingName;
      }
      if (name.isEmpty) {
        unread.add(row);
      } else {
        items.add(ScannedItem(name, qty, sen));
      }
    }
    pendingName = null;
  }

  return ReceiptScan(
    shop: shop,
    items: items,
    subtotalSen: subtotal,
    serviceSen: service,
    sstSen: sst,
    roundingSen: rounding,
    totalSen: total,
    unread: unread,
  );
}
