import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/data/database.dart';
import 'package:share2_money/data/stall_repo.dart';
import 'package:share2_money/features/stall/stall_book.dart';
import 'package:share2_money/money/dates.dart';

/// The profiles table as versions 2 and 3 made it, before step 4 added
/// the daily limit and salary threshold columns.
const _profilesV2 =
    'CREATE TABLE "profiles" ("id" INTEGER NOT NULL, '
    '"seller_name" TEXT NOT NULL DEFAULT \'\', '
    '"stall_name" TEXT NOT NULL DEFAULT \'\', '
    '"product" TEXT NOT NULL DEFAULT \'\', '
    '"stall_set_up" INTEGER NOT NULL DEFAULT 0 CHECK ("stall_set_up" IN (0, 1)), '
    '"sample" INTEGER NOT NULL DEFAULT 0 CHECK ("sample" IN (0, 1)), '
    'PRIMARY KEY ("id"))';

/// stall_nights as versions 2 to 4 made it, before the sample flag.
const _stallNightsV4 =
    'CREATE TABLE "stall_nights" ("night" TEXT NOT NULL, '
    '"resting" INTEGER NOT NULL DEFAULT 0 CHECK ("resting" IN (0, 1)), '
    'PRIMARY KEY ("night"))';

/// qr_payments as versions 2 to 5 made it: today's table without the
/// statement link and has-time flag.
String _withoutV6Columns(String sql) {
  final old = sql
      .replaceFirst(', "tx_id" INTEGER NULL', '')
      .replaceFirst(
        ', "has_time" INTEGER NOT NULL DEFAULT 1 CHECK ("has_time" IN (0, 1))',
        '',
      );
  expect(old.contains('tx_id') || old.contains('has_time'), isFalse);
  return old;
}

/// device_settings as version 7 made it, before the theme.
String _withoutTheme(String sql) {
  final old = sql.replaceFirst(
    ', "theme" TEXT NOT NULL DEFAULT \'system\'',
    '',
  );
  expect(old.contains('theme'), isFalse);
  return old;
}

/// device_settings as versions 7 and 8 made it, before the language.
String _withoutLanguage(String sql) {
  final old = sql.replaceFirst(', "language" TEXT NOT NULL DEFAULT \'en\'', '');
  expect(old.contains('language'), isFalse);
  return old;
}

/// stalls as versions 2 to 11 made it, before the cost of goods and whether
/// the fee came from the box.
String _withoutV12Columns(String sql) {
  final old = sql
      .replaceFirst(', "goods_cost_sen" INTEGER NOT NULL DEFAULT 0', '')
      .replaceFirst(
        ', "fee_from_box" INTEGER NOT NULL DEFAULT 0 CHECK ("fee_from_box" IN (0, 1))',
        '',
      );
  expect(
    old.contains('goods_cost_sen') || old.contains('fee_from_box'),
    isFalse,
  );
  return old;
}

/// device_settings as versions 7 to 10 made it, before the usage choice.
String _withoutUsage(String sql) {
  final old = sql.replaceFirst(
    ', "usage_choice" TEXT NOT NULL DEFAULT \'notAsked\'',
    '',
  );
  expect(old.contains('usage_choice'), isFalse);
  return old;
}

/// places as versions 2 to 9 made it, before the weekly schedule.
String _withoutJadual(String sql) {
  final old = sql.replaceFirst(
    ', "days" INTEGER NOT NULL DEFAULT 0, "closes_at" INTEGER NULL',
    '',
  );
  expect(old.contains('days') || old.contains('closes_at'), isFalse);
  return old;
}

/// stall_nights as versions 10 to 12 made it, before the TNG part.
String _withoutTng(String sql) {
  final old = sql.replaceFirst(
    ', "tng_part" TEXT NOT NULL DEFAULT \'\', '
        '"tng_sen" INTEGER NOT NULL DEFAULT 0',
    '',
  );
  expect(old.contains('tng'), isFalse);
  return old;
}

/// stall_nights as versions 5 to 9 made it, before the rest reason.
String _withoutRestReason(String sql) {
  final old = _withoutTng(
    sql,
  ).replaceFirst(', "rest_reason" TEXT NOT NULL DEFAULT \'\'', '');
  expect(old.contains('rest_reason'), isFalse);
  return old;
}

/// device_settings as versions 7 to 9 made it, before the reminder switch.
String _withoutReminder(String sql) {
  final old = sql.replaceFirst(
    ', "closing_reminder" INTEGER NOT NULL DEFAULT 0 '
        'CHECK ("closing_reminder" IN (0, 1))',
    '',
  );
  expect(old.contains('closing_reminder'), isFalse);
  return old;
}

/// device_settings as [version] made it.
String _deviceSettingsAt(String sql, int version) {
  var old = _withoutUsage(sql);
  if (version < 10) old = _withoutReminder(old);
  if (version < 9) old = _withoutLanguage(old);
  if (version < 8) old = _withoutTheme(old);
  return old;
}

/// SQL for [tables] as [version] made them. Tables that have not changed
/// since are taken from the current schema.
Future<List<String>> oldSchema(
  List<String> tables, {
  required int version,
}) async {
  final fresh = AppDatabase(NativeDatabase.memory());
  final names = tables.map((t) => "'$t'").join(',');
  final sql = await fresh
      .customSelect(
        "SELECT name, sql FROM sqlite_master WHERE type = 'table' "
        'AND name IN ($names)',
      )
      .map(
        (r) => switch (r.read<String>('name')) {
          'profiles' when version < 4 => _profilesV2,
          'stall_nights' when version < 5 => _stallNightsV4,
          'stalls' when version < 12 => _withoutV12Columns(
            r.read<String>('sql'),
          ),
          'qr_payments' when version < 6 => _withoutV6Columns(
            r.read<String>('sql'),
          ),
          'stall_nights' when version < 10 => _withoutRestReason(
            r.read<String>('sql'),
          ),
          'stall_nights' when version < 13 => _withoutTng(
            r.read<String>('sql'),
          ),
          'places' when version < 10 => _withoutJadual(r.read<String>('sql')),
          'device_settings' when version < 11 => _deviceSettingsAt(
            r.read<String>('sql'),
            version,
          ),
          _ => r.read<String>('sql'),
        },
      )
      .get();
  await fresh.close();
  expect(sql, hasLength(tables.length));
  return sql;
}

const _v2Tables = [
  'profiles',
  'places',
  'stall_nights',
  'stalls',
  'qr_payments',
  'stock_buys',
];
const _v3Tables = [..._v2Tables, 'bills', 'bill_people', 'bill_items'];
const _v4Tables = [..._v3Tables, 'transactions'];
const _v5Tables = _v4Tables;
const _v6Tables = _v5Tables;
const _v7Tables = [..._v6Tables, 'device_settings'];
const _v8Tables = [..._v7Tables, 'qr_pictures'];
const _v9Tables = _v8Tables;
const _v10Tables = _v9Tables;
const _v11Tables = _v10Tables;
const _v12Tables = _v11Tables;
const _v13Tables = _v12Tables;

/// A phone on [version] with [tables] and the rows in [inserts].
AppDatabase phoneAt(int version, List<String> tables, List<String> inserts) =>
    AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          if (raw.userVersion == 0) {
            for (final sql in [...tables, ...inserts]) {
              raw.execute(sql);
            }
            raw.userVersion = version;
          }
        },
      ),
    );

Future<int> userVersion(AppDatabase db) async =>
    (await db.customSelect('PRAGMA user_version').getSingle()).read<int>(
      'user_version',
    );

void main() {
  test('1 → 14: creates every table', () async {
    final db = phoneAt(1, const [], const []);
    addTearDown(db.close);
    final tables = await db
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
        .map((r) => r.read<String>('name'))
        .get();
    expect(
      tables,
      containsAll([
        ..._v3Tables,
        'transactions',
        'device_settings',
        'qr_pictures',
      ]),
    );
    expect(await userVersion(db), 14);

    // And the new tables work.
    final id = await db
        .into(db.places)
        .insert(PlacesCompanion.insert(name: 'Taman Melati'));
    expect(id, 1);
  });

  test('2 → 14: adds bills and money, keeps stall data', () async {
    final db = phoneAt(2, await oldSchema(_v2Tables, version: 2), const [
      "INSERT INTO places (name, fee_sen) VALUES ('Taman Melati', 1500)",
      "INSERT INTO profiles (id, seller_name) VALUES (1, 'Aina')",
    ]);
    addTearDown(db.close);

    final place = await db.select(db.places).getSingle();
    expect(place.name, 'Taman Melati');
    expect(place.feeSen, 1500);
    final profile = await db.select(db.profiles).getSingle();
    expect(profile.sellerName, 'Aina');
    expect(profile.salaryThresholdSen, 50000);
    expect(await db.select(db.bills).get(), isEmpty);
    expect(await db.select(db.transactions).get(), isEmpty);
    expect(await userVersion(db), 14);
  });

  test('3 → 14: adds transactions and limit settings, keeps bills', () async {
    final db = phoneAt(3, await oldSchema(_v3Tables, version: 3), const [
      "INSERT INTO profiles (id, stall_name, stall_set_up) VALUES (1, 'Matcha Aina', 1)",
      'INSERT INTO bills (title, date, food_sen, service_sen, sst_sen, created_at) '
          "VALUES ('Mamak', '2026-12-01', 7500, 750, 495, 0)",
    ]);
    addTearDown(db.close);

    final profile = await db.select(db.profiles).getSingle();
    expect(profile.stallName, 'Matcha Aina');
    expect(profile.stallSetUp, isTrue);
    expect(profile.ownDailyLimitSen, isNull);
    expect(profile.salaryThresholdSen, 50000);
    final bill = await db.select(db.bills).getSingle();
    expect(bill.foodSen, 7500);
    expect(await userVersion(db), 14);

    await db
        .into(db.transactions)
        .insert(
          TransactionsCompanion.insert(
            date: '2026-12-02',
            description: 'Tealive',
            sen: 990,
            moneyIn: false,
            category: 'food',
            source: 'hand',
            createdAt: DateTime.utc(2026, 12, 2),
          ),
        );
    expect(await db.select(db.transactions).get(), hasLength(1));
  });

  test(
    '4 → 14: stall nights get a sample flag, keeping your rest days',
    () async {
      final db = phoneAt(4, await oldSchema(_v4Tables, version: 4), const [
        "INSERT INTO stall_nights (night, resting) VALUES ('2026-12-01', 1)",
        'INSERT INTO transactions (date, description, sen, money_in, category, '
            "source, created_at) VALUES ('2026-12-02', 'Tealive', 990, 0, "
            "'food', 'hand', 0)",
        'INSERT INTO profiles (id, own_daily_limit_sen) VALUES (1, 4000)',
      ]);
      addTearDown(db.close);

      final night = await db.select(db.stallNights).getSingle();
      expect(night.night, '2026-12-01');
      expect(night.resting, isTrue);
      expect(night.sample, isFalse); // yours, so clearing the sample keeps it
      expect((await db.select(db.transactions).getSingle()).sen, 990);
      expect((await db.select(db.profiles).getSingle()).ownDailyLimitSen, 4000);
      expect(await userVersion(db), 14);
    },
  );

  test(
    '5 → 14: QR payments get a statement link, keeping every payment',
    () async {
      final db = phoneAt(5, await oldSchema(_v5Tables, version: 5), const [
        'INSERT INTO qr_payments (at, night, description, sen, money_in, source, '
            "guess, decision) VALUES (0, '2026-12-01', 'DuitNow QR', 800, 1, "
            "'hand', 'business', 'business')",
      ]);
      addTearDown(db.close);

      final q = await db.select(db.qrPayments).getSingle();
      expect(q.sen, 800);
      expect(q.decision, 'business');
      expect(q.txId, isNull);
      expect(q.hasTime, isTrue);
      expect(await userVersion(db), 14);
    },
  );

  test("6 → 14: adds this phone's settings, keeping every record", () async {
    final db = phoneAt(6, await oldSchema(_v6Tables, version: 6), const [
      'INSERT INTO transactions (date, description, sen, money_in, category, '
          "source, created_at) VALUES ('2026-12-01', 'GRAB RIDE', 1500, 0, "
          "'transport', 'csv', 0)",
    ]);
    addTearDown(db.close);

    final t = await db.select(db.transactions).getSingle();
    expect((t.description, t.sen), ('GRAB RIDE', 1500));
    expect(await db.select(db.deviceSettings).get(), isEmpty);
    // The lock works on the upgraded phone.
    await db
        .into(db.deviceSettings)
        .insert(DeviceSettingsCompanion.insert(id: const Value(1)));
    expect((await db.select(db.deviceSettings).getSingle()).pinHash, '');
    expect(await userVersion(db), 14);
  });

  test('7 → 14: adds the QR picture and theme, keeping the lock', () async {
    final db = phoneAt(7, await oldSchema(_v7Tables, version: 7), const [
      "INSERT INTO device_settings (id, pin_hash, pin_salt) VALUES (1, 'h', 's')",
      "INSERT INTO profiles (id, stall_name) VALUES (1, 'Kuih Mak Long')",
    ]);
    addTearDown(db.close);

    final d = await db.select(db.deviceSettings).getSingle();
    expect((d.pinHash, d.pinSalt, d.theme), ('h', 's', 'system'));
    expect((d.language, d.usageChoice), ('en', 'notAsked'));
    expect(
      (await db.select(db.profiles).getSingle()).stallName,
      'Kuih Mak Long',
    );
    expect(await db.select(db.qrPictures).get(), isEmpty);
    await db
        .into(db.qrPictures)
        .insert(
          QrPicturesCompanion.insert(id: const Value(1), picture: 'AA=='),
        );
    expect(await db.select(db.qrPictures).get(), hasLength(1));
    expect(await userVersion(db), 14);
  });

  test('8 → 14: adds the language, keeping the lock and theme', () async {
    final db = phoneAt(8, await oldSchema(_v8Tables, version: 8), const [
      'INSERT INTO device_settings (id, pin_hash, pin_salt, theme) '
          "VALUES (1, 'h', 's', 'dark')",
      "INSERT INTO qr_pictures (id, picture) VALUES (1, 'AA==')",
    ]);
    addTearDown(db.close);

    final d = await db.select(db.deviceSettings).getSingle();
    expect((d.pinHash, d.theme, d.language), ('h', 'dark', 'en'));
    expect(d.usageChoice, 'notAsked');
    expect((await db.select(db.qrPictures).getSingle()).picture, 'AA==');
    expect(await userVersion(db), 14);
  });

  test('11 → 14: old nights keep the profit they showed', () async {
    final db = phoneAt(11, await oldSchema(_v11Tables, version: 11), const [
      "INSERT INTO profiles (id, stall_name, stall_set_up) VALUES (1, 'Kuih', 1)",
      'INSERT INTO stalls (night, float_start_sen, float_end_sen, fee_sen, '
          'cash_for_supplies_sen, started_at) '
          "VALUES ('2026-12-15', 10000, 30100, 1500, 5200, 0)",
    ]);
    addTearDown(db.close);

    final snap = await StallRepo(db).load();
    expect(snap.stalls.single.goodsCostSen, 0);
    expect(snap.stalls.single.feeFromBox, isFalse);
    // 301.00 − 100.00 + 52.00 − 15.00 − 52.00
    expect(StallBook.from(snap).nights.values.single.profit, 18600);
    expect(await userVersion(db), 14);
  });

  test('12 → 14: old nights are not marked as TNG or not', () async {
    final db = phoneAt(12, await oldSchema(_v12Tables, version: 12), const [
      'INSERT INTO stalls (night, float_start_sen, float_end_sen, started_at) '
          "VALUES ('2026-12-15', 10000, 30000, 0)",
      'INSERT INTO qr_payments (at, night, sen, money_in, source, decision) '
          "VALUES (0, '2026-12-15', 5000, 1, 'total', 'business')",
      'INSERT INTO stall_nights (night, resting, rest_reason) '
          "VALUES ('2026-12-16', 1, 'hujan')",
    ]);
    addTearDown(db.close);

    final book = StallBook.from(await StallRepo(db).load());
    expect(book.nights[day(2026, 12, 15)]!.profit, 25000);
    expect(book.isResting(day(2026, 12, 16)), isTrue);
    expect(book.snap.restReasons, {'2026-12-16': 'hujan'});
    final m = book.tngMonth(2026, 12);
    expect(m.collected, 0);
    expect(m.notMarked, {day(2026, 12, 15): 5000});
    expect(await userVersion(db), 14);
  });

  test(
    '9 → 14: adds the weekly schedule and rest reasons, keeping data',
    () async {
      final db = phoneAt(9, await oldSchema(_v9Tables, version: 9), const [
        "INSERT INTO places (name, fee_sen) VALUES ('Taman Melati', 1500)",
        "INSERT INTO stall_nights (night, resting) VALUES ('2026-12-01', 1)",
        'INSERT INTO device_settings (id, pin_hash, theme, language) '
            "VALUES (1, 'h', 'dark', 'ms')",
      ]);
      addTearDown(db.close);

      final place = await db.select(db.places).getSingle();
      expect(
        (place.name, place.feeSen, place.days, place.closesAt),
        ('Taman Melati', 1500, 0, null),
      );
      final night = await db.select(db.stallNights).getSingle();
      expect((night.resting, night.restReason), (true, ''));
      final d = await db.select(db.deviceSettings).getSingle();
      expect(
        (d.pinHash, d.theme, d.language, d.closingReminder),
        ('h', 'dark', 'ms', false),
      );
      expect(d.usageChoice, 'notAsked');
      expect(await userVersion(db), 14);
    },
  );

  test(
    '10 → 14: usage counts start as not asked, keeping the schedule',
    () async {
      final db = phoneAt(10, await oldSchema(_v10Tables, version: 10), const [
        'INSERT INTO places (name, fee_sen, days, closes_at) '
            "VALUES ('Taman Melati', 1500, 5, 1380)",
        'INSERT INTO stall_nights (night, resting, rest_reason) '
            "VALUES ('2026-12-01', 1, 'hujan')",
        'INSERT INTO device_settings '
            '(id, pin_hash, theme, language, closing_reminder) '
            "VALUES (1, 'h', 'dark', 'zh', 1)",
      ]);
      addTearDown(db.close);

      final place = await db.select(db.places).getSingle();
      expect(
        (place.name, place.feeSen, place.days, place.closesAt),
        ('Taman Melati', 1500, 5, 1380),
      );
      final night = await db.select(db.stallNights).getSingle();
      expect((night.resting, night.restReason), (true, 'hujan'));
      final d = await db.select(db.deviceSettings).getSingle();
      expect(
        (d.pinHash, d.theme, d.language, d.closingReminder),
        ('h', 'dark', 'zh', true),
      );
      expect(d.usageChoice, 'notAsked');
      expect(await userVersion(db), 14);
    },
  );

  test('13 → 14: no online account yet, keeping data', () async {
    final db = phoneAt(13, await oldSchema(_v13Tables, version: 13), const [
      "INSERT INTO places (name, fee_sen) VALUES ('Taman Melati', 1500)",
    ]);
    addTearDown(db.close);

    expect((await db.select(db.places).getSingle()).name, 'Taman Melati');
    expect(await db.select(db.onlineAccounts).get(), isEmpty);
    expect(await userVersion(db), 14);
  });
}
