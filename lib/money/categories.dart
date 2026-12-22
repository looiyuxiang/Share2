/// Category and business/personal keyword rules, in one table.
///
/// Every keyword matches whole words only. The HTML matched inside words, so
/// "Disney Plus" became Transport (PLUS highway), "current account" became
/// Rent & home, "DigitalOcean" became Bills (Digi) and "service tax" looked
/// like stall supplies (ice).
library;

import '../app/strings.dart';

enum Category {
  income,
  topUp,
  food,
  groceries,
  transport,
  shopping,
  bills,
  rent,
  fun,
  transfers,
  others;

  /// Its name in the language chosen.
  String get label => S.categoryName(this);

  /// Rent and bills don't count toward the daily limit.
  bool get fixed => this == bills || this == rent;
}

/// Turns keyword patterns into one case-insensitive, whole-word regex.
RegExp words(List<String> patterns) => RegExp(
  '(?<![a-z0-9])(?:${patterns.join('|')})(?![a-z0-9])',
  caseSensitive: false,
);

/// Checked in this order for money out; first match wins.
final Map<Category, RegExp> categoryRules = {
  Category.income: words([
    'salary',
    'gaji',
    'payroll',
    'allowance',
    'elaun',
    'bonus',
    'dividend',
    'interest',
    'hibah',
    'profit paid',
    'refund',
    'cashback',
  ]),
  Category.topUp: words([
    'reload',
    'top ?up',
    'topup',
    'own account',
    'own acc',
    'fund transfer to self',
  ]),
  Category.food: words([
    'grab ?food',
    'foodpanda',
    'shopeefood',
    'mamak',
    'restoran',
    'restaurant',
    'kopitiam',
    'starbucks',
    'mcd',
    'mcdonald\'?s?',
    'kfc',
    'zus',
    'tealive',
    'chagee',
    'cafe',
    'coffee',
    'nasi',
    'bakery',
    'sushi',
    'domino\'?s?',
    'pizza',
    'subway',
    'texas',
    'marrybrown',
    'kedai makan',
    'old ?town',
    'secret recipe',
    'boost juice',
    'bubble',
    'mixue',
  ]),
  Category.groceries: words([
    'lotus\'?s?',
    'tesco',
    'aeon(?! ?(?:credit|bank))', // AEON Credit is a loan; AEON Bank a bank
    'giant',
    'mydin',
    'jaya grocer',
    'speedmart',
    'family ?mart',
    '7-?eleven',
    '7 eleven',
    'kk ?mart',
    'econsave',
    'village grocer',
    'nsk',
    'hero market',
  ]),
  Category.transport: words([
    'grab(?! ?food)',
    'petronas',
    'shell',
    'petron',
    'bhp',
    'caltex',
    'toll',
    'plus (?:highway|toll|expressway|malaysia|berhad|bhd)',
    'parking',
    'mrt',
    'lrt',
    'rapid ?kl',
    'rapid',
    'ktm',
    'airasia ride',
    'maxim',
    'indrive',
    'bolt',
    'smart ?tag',
    'touch ?n ?go toll',
    'jpj',
  ]),
  Category.shopping: words([
    'shopee',
    'lazada',
    'zalora',
    'uniqlo',
    'h&m',
    'watsons',
    'guardian',
    'mr ?diy',
    'ikea',
    'tiktok shop',
    'decathlon',
    'padini',
    'cotton on',
    'popular',
    'sephora',
  ]),
  Category.bills: words([
    'aeon credit',
    'hotlink',
    'xpax',
    'tune ?talk',
    'xox',
    'redone',
    'yoodo',
    'tnb',
    'tenaga',
    'unifi',
    'maxis',
    'celcom',
    'digi',
    'u ?mobile',
    'yes',
    'astro',
    'air selangor',
    'ranhill',
    'syabas',
    'indah water',
    'iwk',
    'cukai',
    'insurance',
    'takaful',
    'ptptn',
    'loan',
    'hire purchase',
    'credit card pay(?:ment)?',
    'prudential',
    'great eastern',
    'aia',
  ]),
  Category.rent: words([
    'rent',
    'rental',
    'sewa',
    'rumah',
    'property',
    'condo',
    'maintenance fee',
  ]),
  Category.fun: words([
    'netflix',
    'spotify',
    'gsc',
    'tgv',
    'mbo',
    'steam',
    'youtube',
    'disney',
    'disney ?plus',
    'apple\\.com',
    'google',
    'playstation',
    'nintendo',
    'chatgpt',
    'openai',
    'anthropic',
    'claude',
    'canva',
    'icloud',
  ]),
  Category.transfers: words([
    'duitnow',
    'transfer',
    'ibg',
    'instant trf',
    'giro',
    'fpx',
    'trf',
  ]),
};

enum Direction { moneyIn, moneyOut }

/// The categories to pick from: money out is never Income. Top-up only moves
/// your own money, so it is for statement rows ([topUp]), not for a spending
/// typed by hand.
List<Category> categoriesFor(Direction dir, {bool topUp = false}) => [
  for (final c in Category.values)
    if (switch (c) {
      Category.income => dir == Direction.moneyIn,
      Category.topUp => topUp,
      Category.transfers || Category.others => true,
      _ => dir == Direction.moneyOut,
    })
      c,
];

/// Phone networks. A reload paid to one of these is phone credit (Bills),
/// not moving your own money (Top-up).
final phoneNetworks = words([
  'digi',
  'hotlink',
  'maxis',
  'celcom',
  'xpax',
  'u ?mobile',
  'yes',
  'tune ?talk',
  'xox',
  'redone',
  'yoodo',
]);

/// Guesses a category from a bank description, like the HTML did, with
/// three fixes: phone reloads are Bills, not Top-up; AEON Credit is Bills,
/// not Groceries; and money in that matches no rule is Others, not Income,
/// so it never makes a green salary day.
Category categorize(String description, Direction dir) {
  if (dir == Direction.moneyIn) {
    if (categoryRules[Category.topUp]!.hasMatch(description)) {
      return Category.topUp;
    }
    if (categoryRules[Category.income]!.hasMatch(description)) {
      return Category.income;
    }
    if (categoryRules[Category.transfers]!.hasMatch(description)) {
      return Category.transfers;
    }
    return Category.others;
  }
  if (phoneNetworks.hasMatch(description) &&
      categoryRules[Category.topUp]!.hasMatch(description)) {
    return Category.bills;
  }
  for (final e in categoryRules.entries) {
    if (e.key == Category.income) continue;
    if (e.value.hasMatch(description)) return e.key;
  }
  return Category.others;
}

// ---------------------------------------------------------------------------
// Business or personal, for QR payments

enum Guess { business, personal, unsure }

final supplierWords = words([
  'pasar',
  'borong',
  'wholesale',
  'matcha',
  'milk',
  'susu',
  'cups?',
  'straws?',
  'lids?',
  'ice',
  'ais',
  'gas',
  'tepung',
  'gula',
  'sugar',
  'kotak',
  'plastik',
  'packaging',
  'supplier',
  'trading',
  'enterprise',
  'sdn bhd',
  'speedmart',
  'mydin',
  'lotus\'?s?',
  'giant',
  'aeon',
  'ayam',
  'ikan',
  'sayur',
  'beras',
  'minyak',
  'telur',
]);

final personalWords = words([
  'shopee',
  'lazada',
  'netflix',
  'spotify',
  'grab ride',
  'grab ?food',
  'foodpanda',
  'cinema',
  'gsc',
  'tgv',
  'uniqlo',
  'zalora',
  'astro',
  'ptptn',
  'insurance',
  'mum',
  'mak',
  'ibu',
  'ayah',
  'abah',
  'family',
  'loan',
  'game',
  'steam',
  'apple',
  'google',
]);

final _customerIn = words([
  'duitnow qr',
  'qr payment',
  'payment received',
  'receive from',
  'received from',
  'merchant',
  'qr',
]);
final _reloadIn = words(['reload', 'top ?up', 'cashback', 'refund']);

/// A statement row that is also a stall QR payment: money in that looks
/// like a customer paying by QR, or money out to a supplier. Everything
/// else stays personal money only, so "Payments to check" isn't flooded
/// with your own shopping.
bool isStallQrRow(String description, Direction dir) => dir == Direction.moneyIn
    ? _customerIn.hasMatch(description) && !_reloadIn.hasMatch(description)
    : supplierWords.hasMatch(description);

/// Suggests business or personal with a reason the seller can read.
({Guess guess, String reason}) guessBusiness(
  String description,
  Direction dir,
  int sen,
) {
  if (dir == Direction.moneyIn) {
    if (_customerIn.hasMatch(description) && sen <= 10000) {
      return (
        guess: Guess.business,
        reason: 'Small QR payment, looks like a customer',
      );
    }
    if (sen >= 20000) {
      return (
        guess: Guess.personal,
        reason: 'Big transfer in, could be family or savings, not a sale',
      );
    }
    if (_reloadIn.hasMatch(description)) {
      return (guess: Guess.personal, reason: 'Reload or refund, not a sale');
    }
    return (
      guess: Guess.business,
      reason: 'Money received, probably a customer',
    );
  }
  if (supplierWords.hasMatch(description)) {
    return (
      guess: Guess.business,
      reason: 'Looks like stock or supplies for the stall',
    );
  }
  if (personalWords.hasMatch(description)) {
    return (guess: Guess.personal, reason: 'Looks like personal spending');
  }
  return (guess: Guess.unsure, reason: 'Not sure, please decide');
}
