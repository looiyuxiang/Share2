import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'tables.dart';

part 'database.g.dart';

/// The on-phone database. Money columns are always integer sen and
/// percentages are basis points, never doubles.
///
/// Every schema change bumps [schemaVersion], adds a step to [migration]
/// and a test in test/data/migration_test.dart.
///
/// 1: empty (step 0)
/// 2: profile, places, stall nights, stalls, QR payments, stock buys (step 2)
/// 3: bills, bill people, bill items (step 3)
/// 4: transactions; profile daily limit and salary threshold (step 4)
/// 5: stall nights get a sample flag, so clearing the sample stall can
///    remove its rest day
/// 6: QR payments link to their statement row and say if the time is known
///    (step 5)
/// 7: device settings: app lock and when the last backup was made (step 6)
/// 8: the QR picture to show customers; this phone's theme
/// 9: this phone's language
/// 10: the weekly jadual (place weekdays and closing time), why you rested,
///     and the closing-time reminder switch
/// 11: this phone's answer to "may the app count how it is used"
/// 12: stalls keep what tonight's goods cost, and if the fee came from the box
/// 13: how much of a night's QR money came through a TNG merchant QR
/// 14: the account this browser saves online to (web version)
@DriftDatabase(
  tables: [
    Profiles,
    Places,
    StallNights,
    Stalls,
    QrPayments,
    StockBuys,
    Bills,
    BillPeople,
    BillItems,
    Transactions,
    DeviceSettings,
    QrPictures,
    OnlineAccounts,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  AppDatabase.onPhone()
    : super(
        driftDatabase(
          name: 'share2_money',
          // Both files are put in web/ by tool/build_web.sh.
          web: DriftWebOptions(
            sqlite3Wasm: Uri.parse('sqlite3.wasm'),
            driftWorker: Uri.parse('drift_worker.js'),
          ),
        ),
      );

  @override
  int get schemaVersion => 14;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(profiles);
        await m.createTable(places);
        await m.createTable(stallNights);
        await m.createTable(stalls);
        await m.createTable(qrPayments);
        await m.createTable(stockBuys);
      }
      if (from < 3) {
        await m.createTable(bills);
        await m.createTable(billPeople);
        await m.createTable(billItems);
      }
      if (from < 4) {
        await m.createTable(transactions);
        // Version 2 made the profiles table without these columns.
        if (from >= 2) {
          await m.addColumn(profiles, profiles.ownDailyLimitSen);
          await m.addColumn(profiles, profiles.salaryThresholdSen);
        }
      }
      // Versions 2 to 4 made stall_nights without the sample flag.
      if (from >= 2 && from < 5) {
        await m.addColumn(stallNights, stallNights.sample);
      }
      // Versions 2 to 5 made qr_payments without these.
      if (from >= 2 && from < 6) {
        await m.addColumn(qrPayments, qrPayments.txId);
        await m.addColumn(qrPayments, qrPayments.hasTime);
      }
      if (from < 7) {
        await m.createTable(deviceSettings);
      }
      // Version 7 made device_settings without the theme.
      if (from == 7) {
        await m.addColumn(deviceSettings, deviceSettings.theme);
      }
      if (from < 8) {
        await m.createTable(qrPictures);
      }
      // Versions 7 and 8 made device_settings without the language.
      if (from >= 7 && from < 9) {
        await m.addColumn(deviceSettings, deviceSettings.language);
      }
      // Versions 2 to 9 made places and stall_nights without these.
      if (from >= 2 && from < 10) {
        await m.addColumn(places, places.days);
        await m.addColumn(places, places.closesAt);
        await m.addColumn(stallNights, stallNights.restReason);
      }
      // Versions 7 to 9 made device_settings without the reminder switch.
      if (from >= 7 && from < 10) {
        await m.addColumn(deviceSettings, deviceSettings.closingReminder);
      }
      // Versions 7 to 10 made device_settings without the usage choice.
      if (from >= 7 && from < 11) {
        await m.addColumn(deviceSettings, deviceSettings.usageChoice);
      }
      // Versions 2 to 11 made stalls without these.
      if (from >= 2 && from < 12) {
        await m.addColumn(stalls, stalls.goodsCostSen);
        await m.addColumn(stalls, stalls.feeFromBox);
      }
      // Versions 2 to 12 made stall_nights without these.
      if (from >= 2 && from < 13) {
        await m.addColumn(stallNights, stallNights.tngPart);
        await m.addColumn(stallNights, stallNights.tngSen);
      }
      if (from < 14) {
        await m.createTable(onlineAccounts);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.onPhone();
  ref.onDispose(db.close);
  return db;
});
