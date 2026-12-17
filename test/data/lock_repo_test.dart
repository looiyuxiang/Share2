import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/data/database.dart';
import 'package:share2_money/data/lock_repo.dart';

String hex(List<int> b) =>
    b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();

void main() {
  test('PBKDF2-HMAC-SHA256 matches the published test vectors', () {
    final salt = 'salt'.codeUnits;
    expect(
      hex(pbkdf2('password', salt, rounds: 1)),
      '120fb6cffcf8b32c43e7225256c4f837a86548c92ccc35480805987cb70be17b',
    );
    expect(
      hex(pbkdf2('password', salt, rounds: 2)),
      'ae4d0c95af6b46d32d0adff928f06dd02a303f8ef3c251dfd6e2d85a95474c43',
    );
    expect(
      hex(pbkdf2('password', salt, rounds: 4096)),
      'c5e478d59288c841aa530db6845c4c8d962893a001ce4e11a4963873aa98134a',
    );
  });

  test('a PIN is 4 to 6 digits', () {
    expect(['1234', '123456'].every(validPin), isTrue);
    expect(['123', '1234567', '12a4', ' 1234', ''].any(validPin), isFalse);
  });

  test(
    'wrong tries: free 4, then 30 seconds, doubling, at most 15 minutes',
    () {
      expect(
        [for (var i = 1; i <= 4; i++) waitAfter(i)],
        [for (var i = 1; i <= 4; i++) Duration.zero],
      );
      expect(waitAfter(5), const Duration(seconds: 30));
      expect(waitAfter(6), const Duration(seconds: 60));
      expect(waitAfter(9), const Duration(minutes: 8));
      expect(waitAfter(10), const Duration(minutes: 15));
      expect(waitAfter(50), const Duration(minutes: 15));
    },
  );

  group('the lock', () {
    late AppDatabase db;
    late LockRepo repo;
    final t0 = DateTime(2026, 12, 17, 21);
    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repo = LockRepo(db, random: Random(1));
    });
    tearDown(() => db.close());

    test('off until a PIN is set; the PIN is never stored', () async {
      expect((await repo.load()).pinHash, isEmpty);
      expect(await repo.check('0000', t0), isA<PinOk>());
      await repo.setPin('2468');
      final s = await repo.load();
      expect(s.pinHash, isNot(contains('2468')));
      expect(s.pinSalt, isNotEmpty);
      expect(await repo.check('2468', t0), isA<PinOk>());
      expect(await repo.check('1357', t0), isA<PinWrong>());
      expect(() => repo.setPin('12'), throwsArgumentError);
    });

    test('five wrong PINs make you wait, even the right one', () async {
      await repo.setPin('2468');
      for (var i = 0; i < 4; i++) {
        final r = await repo.check('0000', t0);
        expect((r as PinWrong).wait, Duration.zero);
      }
      final fifth = await repo.check('0000', t0);
      expect((fifth as PinWrong).wait, const Duration(seconds: 30));
      final early = await repo.check(
        '2468',
        t0.add(const Duration(seconds: 10)),
      );
      expect((early as PinWait).until, t0.add(const Duration(seconds: 30)));

      // After the wait the right PIN works, and the count starts again.
      final later = t0.add(const Duration(seconds: 31));
      expect(await repo.check('2468', later), isA<PinOk>());
      final s = await repo.load();
      expect((s.wrongTries, s.waitUntil), (0, null));
    });

    test('a new PIN gets a new salt; turning off clears everything', () async {
      await repo.setPin('2468');
      await repo.setFingerprint(true);
      final a = await repo.load();
      await repo.setPin('2468');
      final b = await repo.load();
      expect(b.pinSalt, isNot(a.pinSalt));
      expect(b.pinHash, isNot(a.pinHash));
      expect(b.fingerprint, isTrue);

      await repo.markBackup(t0);
      await repo.removePin();
      final c = await repo.load();
      expect((c.pinHash, c.fingerprint), ('', false));
      expect(c.lastBackupAt, t0);
    });
  });

  test(
    'the theme is kept per phone, and an unknown one means system',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = LockRepo(db);
      expect(themeOf(await repo.load()), AppTheme.system);
      await repo.setTheme(AppTheme.light);
      expect(themeOf(await repo.load()), AppTheme.light);
      await repo.setPin('1357');
      expect(themeOf(await repo.load()), AppTheme.light);
      await db.customStatement("UPDATE device_settings SET theme = 'pink'");
      expect(themeOf(await repo.load()), AppTheme.system);
    },
  );
}
