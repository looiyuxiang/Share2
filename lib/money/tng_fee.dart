import 'sen.dart';

/// TNG Digital's fee for merchants, from 1 January 2027:
/// https://www.malaymail.com/news/tech-gadgets/2026/12/14/will-you-pay-more-to-scan-a-tng-ewallet-qr-code-from-jan-1-2027-no-the-merchant-does/247160
///
/// 0.5% of what a TNG merchant QR or payment link collects in a calendar
/// month, whichever app the customer pays with. At RM4,000.00 or less, all of
/// it is paid back by the 20th of the next month. Above that, it is on the
/// whole month, the first RM4,000.00 too.
const tngFeeBp = 50; // 0.5%
const tngFreeLimitSen = 400000; // RM4,000.00
final tngFeeStarts = DateTime(2027);

/// Stall says how near the limit you are from here on.
const tngNearLimitSen = 320000; // RM3,200.00

/// How much of a night's QR money came through a TNG merchant QR.
enum TngPart {
  none,
  all,
  part;

  /// Null when it was never answered.
  static TngPart? of(String key) => values.asNameMap()[key];
}

/// The seller's answer for one night. [sen] is only for [TngPart.part]:
/// "all" follows the night's QR money when it is fixed later.
class TngAnswer {
  const TngAnswer(this.part, [this.sen = 0]);
  final TngPart part;
  final int sen;

  /// The TNG part of [qrIn], never more than all of it.
  int of(int qrIn) => switch (part) {
    TngPart.none => 0,
    TngPart.all => qrIn,
    TngPart.part => sen > qrIn ? qrIn : sen,
  };
}

/// One calendar month of TNG merchant money and what it costs.
class TngMonth {
  const TngMonth({
    required this.month,
    required this.collected,
    this.notMarked = const {},
  });

  final DateTime month;

  /// Money through the TNG merchant QR this month.
  final int collected;

  /// Night → QR money that was never marked as TNG or not. Not in
  /// [collected].
  final Map<DateTime, int> notMarked;

  bool get hasFee => !month.isBefore(tngFeeStarts);
  bool get overLimit => collected > tngFreeLimitSen;

  /// How much more keeps the whole fee refunded.
  int get left => overLimit ? 0 : tngFreeLimitSen - collected;

  /// What TNG takes. An estimate: TNG rounds every payment by itself.
  int get fee => hasFee ? percentOf(collected, tngFeeBp) : 0;
  int get refund => overLimit ? 0 : fee;
  int get cost => fee - refund;

  /// The refund comes by this day, or the next working day.
  DateTime get refundBy => DateTime(month.year, month.month + 1, 20);
}
