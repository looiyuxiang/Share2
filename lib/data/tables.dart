import 'package:drift/drift.dart';

// Money columns are integer sen. Night dates are text 'YYYY-MM-DD' (the date
// the night started), so they never shift with time zones.
// `sample` marks rows made by "Try a sample stall", so they can be cleared.

/// One row (id 1): who you are and what you sell.
class Profiles extends Table {
  IntColumn get id => integer()();
  TextColumn get sellerName => text().withDefault(const Constant(''))();
  TextColumn get stallName => text().withDefault(const Constant(''))();
  TextColumn get product => text().withDefault(const Constant(''))();
  BoolColumn get stallSetUp => boolean().withDefault(const Constant(false))();

  /// Set up by "Try a sample stall"; clearing the sample resets it.
  BoolColumn get sample => boolean().withDefault(const Constant(false))();

  /// Your own daily spending limit; null = worked out from income (v4).
  IntColumn get ownDailyLimitSen => integer().nullable()();

  /// Income of at least this on a day makes it a green salary day (v4).
  IntColumn get salaryThresholdSen =>
      integer().withDefault(const Constant(50000))();

  @override
  Set<Column> get primaryKey => {id};
}

class Places extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get feeSen => integer().withDefault(const Constant(0))();

  /// The jadual: which weekdays you sell here, as bits. Monday is 1,
  /// Tuesday 2, Wednesday 4 ... Sunday 64. 0 = not on a fixed day (v10).
  IntColumn get days => integer().withDefault(const Constant(0))();

  /// When the pasar closes, in minutes after midnight (23:00 = 1380).
  /// Before 4am means after midnight, e.g. 30 = 12:30am. Null = not set
  /// (v10).
  IntColumn get closesAt => integer().nullable()();

  /// Hidden from pickers but kept, so old nights keep their place name.
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  BoolColumn get sample => boolean().withDefault(const Constant(false))();
}

/// What belongs to a whole night, not to one stall: marked "Not selling"
/// (stall rows on that night are kept), and how much QR money was TNG.
class StallNights extends Table {
  TextColumn get night => text()();
  BoolColumn get resting => boolean().withDefault(const Constant(false))();

  /// A rest night made by "Try a sample stall", so clearing it can remove
  /// it (v5). Marking the night yourself makes it yours.
  BoolColumn get sample => boolean().withDefault(const Constant(false))();

  /// Why you rested: 'hujan', 'takBuka', or '' (no reason given) (v10).
  TextColumn get restReason => text().withDefault(const Constant(''))();

  /// How much of the night's QR money came through a TNG merchant QR: 'none',
  /// 'all', 'part' ([tngSen] of it), or '' (not answered) (v13).
  TextColumn get tngPart => text().withDefault(const Constant(''))();
  IntColumn get tngSen => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {night};
}

class Stalls extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get night => text()();
  IntColumn get placeId => integer().nullable().references(Places, #id)();
  TextColumn get runBy => text().withDefault(const Constant(''))();
  IntColumn get floatStartSen => integer()();

  /// Null until packed up. A stall stays on Tonight until this is set,
  /// even past midnight.
  IntColumn get floatEndSen => integer().nullable()();
  IntColumn get sold => integer().withDefault(const Constant(0))();
  IntColumn get feeSen => integer().withDefault(const Constant(0))();
  IntColumn get cashForSuppliesSen =>
      integer().withDefault(const Constant(0))();
  IntColumn get cashTakenSen => integer().withDefault(const Constant(0))();

  /// What tonight's goods cost, paid from outside the box: chicken, rice,
  /// the goods sold (v12).
  IntColumn get goodsCostSen => integer().withDefault(const Constant(0))();

  /// The stall fee was paid out of the cash box, so that cash is missing from
  /// the box at the end (v12). Older nights stay as they were: false.
  BoolColumn get feeFromBox => boolean().withDefault(const Constant(false))();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get packedAt => dateTime().nullable()();
  BoolColumn get sample => boolean().withDefault(const Constant(false))();
}

/// QR money in and out. Filled by TNG screenshots and e-wallet statements
/// (step 5); the sample stall adds some.
class QrPayments extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get at => dateTime()();

  /// The night it belongs to: before 4am counts toward the night before.
  TextColumn get night => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  IntColumn get sen => integer()();
  BoolColumn get moneyIn => boolean()();

  /// screenshot, statement, hand, sample, or total: the one QR total typed
  /// at pack up (see NightQr)
  TextColumn get source => text()();

  /// business, personal, unsure
  TextColumn get guess => text().withDefault(const Constant('unsure'))();
  TextColumn get guessReason => text().withDefault(const Constant(''))();

  /// The seller's own call: business, personal, or null = not decided.
  TextColumn get decision => text().nullable()();
  BoolColumn get sample => boolean().withDefault(const Constant(false))();

  /// The statement row this payment also appears as, if any (v6). Business
  /// payments are left out of Money's totals through this link.
  IntColumn get txId => integer().nullable()();

  /// False when only the date is known, as in most statements (v6).
  BoolColumn get hasTime => boolean().withDefault(const Constant(true))();
}

@DataClassName('StockRow')
class StockBuys extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();

  /// The day bought; charged from the first selling night on or after it.
  TextColumn get bought => text()();
  IntColumn get costSen => integer()();
  IntColumn get nights => integer()();
  BoolColumn get sample => boolean().withDefault(const Constant(false))();
}

// ---- Split bill (version 3). A saved bill is frozen: each person's share and
// its working are stored as they were when saved.

@DataClassName('BillRow')
class Bills extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();

  /// 'YYYY-MM-DD'
  TextColumn get date => text()();
  IntColumn get foodSen => integer()();
  IntColumn get serviceSen => integer().withDefault(const Constant(0))();
  IntColumn get sstSen => integer().withDefault(const Constant(0))();

  /// The total printed on the receipt, if known.
  IntColumn get receiptTotalSen => integer().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

@DataClassName('BillPersonRow')
class BillPeople extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get billId =>
      integer().references(Bills, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get name => text()();

  /// The phone's owner. Decides "friends owe you" or "you owe".
  BoolColumn get isMe => boolean().withDefault(const Constant(false))();
  BoolColumn get isPayer => boolean().withDefault(const Constant(false))();
  IntColumn get shareSen => integer()();

  /// JSON list of [label, sen]: the working shown to this person.
  TextColumn get working => text().withDefault(const Constant('[]'))();
  BoolColumn get paid => boolean().withDefault(const Constant(false))();
}

@DataClassName('BillItemRow')
class BillItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get billId =>
      integer().references(Bills, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get name => text()();
  IntColumn get priceSen => integer()();
  IntColumn get qty => integer()();
  BoolColumn get shared => boolean().withDefault(const Constant(false))();

  /// Positions of the people who tapped, in tap order, comma-separated.
  TextColumn get taps => text().withDefault(const Constant(''))();
}

// ---- Money (version 4): your own spending and income.

@DataClassName('TxRow')
class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// 'YYYY-MM-DD'
  TextColumn get date => text()();
  TextColumn get description => text()();

  /// Always positive; [moneyIn] says which way.
  IntColumn get sen => integer()();
  BoolColumn get moneyIn => boolean()();

  /// A Category name, e.g. food, topUp.
  TextColumn get category => text()();

  /// Bank or e-wallet, e.g. Maybank. Empty when added by hand.
  TextColumn get bank => text().withDefault(const Constant(''))();

  /// hand, csv, pdf, sample
  TextColumn get source => text()();

  /// Left out of totals by the seller.
  BoolColumn get leftOut => boolean().withDefault(const Constant(false))();
  BoolColumn get sample => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
}

// ---- This phone only (version 7). Never in a backup, so restoring one on a
// new phone never brings an old PIN with it.

@DataClassName('DeviceSettingsRow')
class DeviceSettings extends Table {
  IntColumn get id => integer()();

  /// PBKDF2-HMAC-SHA256 of the PIN, base64. Empty = no lock.
  TextColumn get pinHash => text().withDefault(const Constant(''))();
  TextColumn get pinSalt => text().withDefault(const Constant(''))();

  /// Fingerprint (or face) can unlock too. The PIN always works.
  BoolColumn get fingerprint => boolean().withDefault(const Constant(false))();

  /// Wrong PINs in a row, and when the next try is allowed.
  IntColumn get wrongTries => integer().withDefault(const Constant(0))();
  DateTimeColumn get waitUntil => dateTime().nullable()();

  DateTimeColumn get lastBackupAt => dateTime().nullable()();

  /// system, light or dark (v8).
  TextColumn get theme => text().withDefault(const Constant('system'))();

  /// en, ms or zh (v9).
  TextColumn get language => text().withDefault(const Constant('en'))();

  /// Remind me to pack up and count before each jadual closing time (v10).
  BoolColumn get closingReminder =>
      boolean().withDefault(const Constant(false))();

  /// May the app count how it is used: notAsked, yes or no (v11).
  TextColumn get usageChoice =>
      text().withDefault(const Constant('notAsked'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// One row (id 1): the seller's DuitNow / TNG QR picture, to show customers
/// (v8). Kept apart from the profile so the stall screens never load it.
@DataClassName('QrPictureRow')
class QrPictures extends Table {
  IntColumn get id => integer()();

  /// The picture file (PNG or JPEG), base64, so a backup can hold it.
  TextColumn get picture => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One row (id 1) while this browser saves online (v14, web version only).
/// Kept in the same database as the records, so a cleared browser loses both
/// together and the next sign-in starts from the online copy. Never in a
/// backup.
@DataClassName('OnlineRow')
class OnlineAccounts extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();

  /// The signed-in session. Empty = signed out by the server: sign in again.
  TextColumn get token => text()();

  /// The online save this browser's records last matched, and the
  /// fingerprint of those records. 0 and '' before the first save.
  IntColumn get revision => integer().withDefault(const Constant(0))();
  TextColumn get savedHash => text().withDefault(const Constant(''))();

  /// The fingerprint of a save on its way, in case the answer never comes.
  TextColumn get sendingHash => text().withDefault(const Constant(''))();
  DateTimeColumn get savedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
