import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/data/backup.dart';
import 'package:share2_money/data/bill_repo.dart';
import 'package:share2_money/data/database.dart';
import 'package:share2_money/data/lock_repo.dart';
import 'package:share2_money/data/money_repo.dart';
import 'package:share2_money/data/qr_picture_repo.dart';
import 'package:share2_money/data/stall_repo.dart';
import 'package:share2_money/features/money/sample_money.dart';
import 'package:share2_money/features/split/bill_draft.dart';
import 'package:share2_money/features/stall/sample_stall.dart';
import 'package:share2_money/money/dates.dart';

final now = DateTime(2026, 12, 17, 21, 5);

/// Every row of every backed-up table.
Future<Map<String, List<Map<String, Object?>>>> dump(AppDatabase db) async =>
    (jsonDecode(await makeBackup(db, now))['tables'] as Map).map(
      (k, v) => MapEntry(k as String, [
        for (final r in v as List) (r as Map).cast<String, Object?>(),
      ]),
    );

Future<void> fill(AppDatabase db) async {
  await loadSampleStall(StallRepo(db), now);
  await QrPictureRepo(db).save(Uint8List.fromList([137, 80, 78, 71, 1, 2]));
  await MoneyRepo(db).loadSample(sampleMoney(now), now);
  var d = withSample(BillDraft.fresh('Xiang')).addPerson('Ali');
  d = d.copyWith(tapperId: meId);
  for (final i in d.items) {
    for (var k = 0; k < i.qty; k++) {
      d = d.tap(i.id);
    }
  }
  await BillRepo(db).save(
    d.copyWith(payerId: meId),
    date: day(2026, 12, 17),
    now: now,
  );
}

void main() {
  late AppDatabase a, b;
  setUp(() {
    a = AppDatabase(NativeDatabase.memory());
    b = AppDatabase(NativeDatabase.memory());
  });
  tearDown(() async {
    await a.close();
    await b.close();
  });

  test('a backup restored on a new phone has every record', () async {
    await fill(a);
    final before = await dump(a);
    expect(before['transactions'], isNotEmpty);
    expect(before['stalls'], isNotEmpty);
    expect(before['bill_items'], isNotEmpty);
    expect(before.containsKey('device_settings'), isFalse);
    expect(before['qr_pictures'], hasLength(1));

    await restoreBackup(b, await makeBackup(a, now));
    expect(await dump(b), before);
    expect(await QrPictureRepo(b).load(), [137, 80, 78, 71, 1, 2]);
    // Amounts are still integer sen.
    final t = (await MoneyRepo(b).load()).first;
    expect(t.tx.sen, isA<int>());
  });

  test(
    'restoring replaces what was there, but keeps this phone\'s lock',
    () async {
      await fill(a);
      final file = await makeBackup(a, now);
      await StallRepo(b).saveSetup(
        stallName: 'Other stall',
        product: 'Kuih',
        places: const [PlaceDraft(name: 'Bazar', feeSen: 1000)],
      );
      await LockRepo(b).setPin('2468');
      await restoreBackup(b, file);
      expect(await dump(b), await dump(a));
      expect((await LockRepo(b).load()).pinHash, isNotEmpty);
    },
  );

  test('delete all records empties every table but keeps the lock', () async {
    await fill(a);
    await LockRepo(a).setPin('2468');
    await LockRepo(a).setTheme(AppTheme.dark);
    await deleteAllRecords(a);
    final after = await dump(a);
    expect(after.values.every((rows) => rows.isEmpty), isTrue);
    expect(after.keys, containsAll(['transactions', 'stalls', 'qr_pictures']));
    final s = await LockRepo(a).load();
    expect(s.pinHash, isNotEmpty);
    expect(themeOf(s), AppTheme.dark);
    expect((await StallRepo(a).load()).profile.stallSetUp, isFalse);
  });

  test('a backup from version 7, before the QR picture, restores', () async {
    await fill(a);
    final j = jsonDecode(await makeBackup(a, now)) as Map<String, dynamic>;
    j['schema'] = 7;
    (j['tables'] as Map).remove('qr_pictures');
    await QrPictureRepo(b).save(Uint8List.fromList([1]));
    await restoreBackup(b, jsonEncode(j));
    expect(await QrPictureRepo(b).load(), isNull);
    expect((await dump(b))['transactions'], (await dump(a))['transactions']);
  });

  test('what a backup holds, before restoring', () async {
    await fill(a);
    final info = readBackupInfo(b, await makeBackup(a, now));
    final snap = await StallRepo(a).load();
    expect(info.made, now);
    expect(info.transactions, (await MoneyRepo(a).load()).length);
    expect(info.stallNights, {for (final s in snap.stalls) s.night}.length);
    expect(info.qrPayments, snap.qr.length);
    expect(info.bills, 1);
  });

  group('a bad file changes nothing', () {
    late String good;
    late Map<String, List<Map<String, Object?>>> before;
    setUp(() async {
      await fill(a);
      good = await makeBackup(a, now);
      await StallRepo(b).saveSetup(
        stallName: 'Mine',
        product: 'Kuih',
        places: const [PlaceDraft(name: 'Bazar', feeSen: 1000)],
      );
      before = await dump(b);
    });

    Future<void> expectProblem(String file, BackupProblem p) async {
      await expectLater(
        restoreBackup(b, file),
        throwsA(isA<BackupException>().having((e) => e.problem, 'problem', p)),
      );
      expect(await dump(b), before);
    }

    Map<String, dynamic> edit() => jsonDecode(good) as Map<String, dynamic>;

    test('not a backup', () async {
      await expectProblem('Date,Description\n', BackupProblem.notBackup);
      await expectProblem('{"app": "other"}', BackupProblem.notBackup);
    });

    test('from a newer app', () async {
      await expectProblem(
        jsonEncode(edit()..['schema'] = 99),
        BackupProblem.tooNew,
      );
    });

    test('an unknown column or table', () async {
      final j = edit();
      (j['tables']['transactions'] as List).first['extra'] = 1;
      await expectProblem(jsonEncode(j), BackupProblem.damaged);
      final k = edit();
      (k['tables'] as Map)['nope'] = [];
      await expectProblem(jsonEncode(k), BackupProblem.damaged);
    });

    test('a broken row, late in the file', () async {
      final j = edit();
      (j['tables']['transactions'] as List).last['sen'] = null;
      await expectProblem(jsonEncode(j), BackupProblem.damaged);
    });

    test('a money amount that is not whole sen', () async {
      final j = edit();
      (j['tables']['transactions'] as List).first['sen'] = 12.5;
      await expectProblem(jsonEncode(j), BackupProblem.damaged);
    });
  });

  test(
    'a backup from an older version fills new columns with defaults',
    () async {
      await fill(a);
      final j = jsonDecode(await makeBackup(a, now)) as Map<String, dynamic>;
      j['schema'] = 5;
      for (final r in j['tables']['qr_payments'] as List) {
        (r as Map)
          ..remove('tx_id')
          ..remove('has_time');
      }
      await restoreBackup(b, jsonEncode(j));
      final qr = (await StallRepo(b).load()).qr;
      expect(qr, isNotEmpty);
      expect(qr.every((q) => q.hasTime && q.txId == null), isTrue);
    },
  );
}
