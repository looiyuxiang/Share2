/// Words the app itself wrote into saved records are kept in English in the
/// database, and turned into the language chosen when shown. So changing the
/// language also changes old records, and no record has to be rewritten.
/// Anything the seller typed, or that came from a bank, is shown as it is.
library;

import 'strings.dart';

const _en = WordsEn();

/// A guess reason or a payment name the app wrote.
String savedText(String saved) {
  if (saved == _en.guessSmallQr) return S.guessSmallQr;
  if (saved == _en.guessBigTransfer) return S.guessBigTransfer;
  if (saved == _en.guessReload) return S.guessReload;
  if (saved == _en.guessReceived) return S.guessReceived;
  if (saved == _en.guessSupplies) return S.guessSupplies;
  if (saved == _en.guessPersonal) return S.guessPersonal;
  if (saved == _en.guessNotSure) return S.guessNotSure;
  if (saved == _en.paymentReceived) return S.paymentReceived;
  if (saved == _en.payment) return S.payment;
  return saved;
}

/// A bank from the upload list; only "Other" is a word.
String bankName(String saved) => saved == _en.otherBank ? S.otherBank : saved;

/// You are "Me" on a bill unless you gave a name.
String personName(String saved, {required bool isMe}) =>
    isMe && Language.values.any((l) => l.words.me == saved) ? S.me : saved;

const _amount = r'[−-]?RM[\d,]+\.\d{2}';
const _charge = r'(Service charge \+ SST|Service charge|SST)';
final _shared = RegExp(
  '^(.*) \\(((?:\\d+ × $_amount = )?)($_amount) shared ÷ (\\d+)\\)\$',
);
final _chargeEqual = RegExp('^$_charge: ($_amount) ÷ (\\d+) people\$');
final _chargeByFood = RegExp(
  '^$_charge: ($_amount) ÷ ($_amount) food × ($_amount)\$',
);

/// A line of a person's working on a bill, as splitBill wrote it.
String workingLabel(String saved) {
  if (saved == _en.rounding) return S.rounding;
  if (saved == _en.roundingPayer) return S.roundingPayer;
  var m = _shared.firstMatch(saved);
  if (m != null) {
    return S.sharedWorking(m[1]!, m[2]!, m[3]!, int.parse(m[4]!));
  }
  String charge(String c) => c.replaceFirst(_en.serviceCharge, S.serviceCharge);
  m = _chargeEqual.firstMatch(saved);
  if (m != null) {
    return S.chargeEqualWorking(charge(m[1]!), m[2]!, int.parse(m[3]!));
  }
  m = _chargeByFood.firstMatch(saved);
  if (m != null) {
    return S.chargeWorking(charge(m[1]!), m[2]!, m[3]!, m[4]!);
  }
  return saved;
}
