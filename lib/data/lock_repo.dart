import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/strings.dart';
import 'database.dart';

/// PINs are 4 to 6 digits.
bool validPin(String pin) => RegExp(r'^\d{4,6}$').hasMatch(pin);

/// PBKDF2-HMAC-SHA256, one 32-byte block. Slow on purpose, so a copied
/// database can't be tried against every PIN in a blink.
Uint8List pbkdf2(String pin, List<int> salt, {int rounds = 10000}) {
  final mac = Hmac(sha256, utf8.encode(pin));
  var u = mac.convert([...salt, 0, 0, 0, 1]).bytes;
  final out = Uint8List.fromList(u);
  for (var i = 1; i < rounds; i++) {
    u = mac.convert(u).bytes;
    for (var j = 0; j < out.length; j++) {
      out[j] ^= u[j];
    }
  }
  return out;
}

/// After 5 wrong PINs, each wrong try makes you wait: 30 seconds, then
/// double, up to 15 minutes.
Duration waitAfter(int wrongTries) {
  if (wrongTries < 5) return Duration.zero;
  final s = 30 * pow(2, min(wrongTries - 5, 5)).toInt();
  return Duration(seconds: min(s, 15 * 60));
}

sealed class PinCheck {
  const PinCheck();
}

class PinOk extends PinCheck {
  const PinOk();
}

class PinWrong extends PinCheck {
  const PinWrong(this.wait);

  /// Zero, or how long before the next try.
  final Duration wait;
}

class PinWait extends PinCheck {
  const PinWait(this.until);
  final DateTime until;
}

class LockRepo {
  LockRepo(this.db, {Random? random}) : _random = random ?? Random.secure();
  final AppDatabase db;
  final Random _random;

  static const _empty = DeviceSettingsRow(
    id: 1,
    pinHash: '',
    pinSalt: '',
    fingerprint: false,
    wrongTries: 0,
    theme: 'system',
    language: 'en',
    closingReminder: false,
    usageChoice: 'notAsked',
  );

  Future<DeviceSettingsRow> load() async =>
      await (db.select(
        db.deviceSettings,
      )..where((d) => d.id.equals(1))).getSingleOrNull() ??
      _empty;

  Stream<DeviceSettingsRow> watch() async* {
    yield await load();
    await for (final _ in db.tableUpdates(
      TableUpdateQuery.onTable(db.deviceSettings),
    )) {
      yield await load();
    }
  }

  Future<void> _save(DeviceSettingsCompanion c) => db
      .into(db.deviceSettings)
      .insert(c.copyWith(id: const Value(1)), onConflict: DoUpdate((_) => c));

  Future<void> setPin(String pin) async {
    if (!validPin(pin)) throw ArgumentError('A PIN is 4 to 6 digits');
    final salt = [for (var i = 0; i < 16; i++) _random.nextInt(256)];
    await _save(
      DeviceSettingsCompanion(
        pinHash: Value(base64.encode(pbkdf2(pin, salt))),
        pinSalt: Value(base64.encode(salt)),
        wrongTries: const Value(0),
        waitUntil: const Value(null),
      ),
    );
  }

  Future<void> removePin() => _save(
    const DeviceSettingsCompanion(
      pinHash: Value(''),
      pinSalt: Value(''),
      fingerprint: Value(false),
      wrongTries: Value(0),
      waitUntil: Value(null),
    ),
  );

  Future<void> setFingerprint(bool on) =>
      _save(DeviceSettingsCompanion(fingerprint: Value(on)));

  /// Checks [pin], counting wrong tries even across app restarts.
  Future<PinCheck> check(String pin, DateTime now) async {
    final s = await load();
    if (s.pinHash.isEmpty) return const PinOk();
    final wait = s.waitUntil;
    if (wait != null && now.isBefore(wait)) return PinWait(wait);
    final hash = base64.encode(pbkdf2(pin, base64.decode(s.pinSalt)));
    if (hash == s.pinHash) {
      await unlocked();
      return const PinOk();
    }
    final tries = s.wrongTries + 1;
    final w = waitAfter(tries);
    await _save(
      DeviceSettingsCompanion(
        wrongTries: Value(tries),
        waitUntil: Value(w == Duration.zero ? null : now.add(w)),
      ),
    );
    return PinWrong(w);
  }

  /// Fingerprint worked, or the PIN did: start counting again.
  Future<void> unlocked() => _save(
    const DeviceSettingsCompanion(wrongTries: Value(0), waitUntil: Value(null)),
  );

  Future<void> markBackup(DateTime at) =>
      _save(DeviceSettingsCompanion(lastBackupAt: Value(at)));

  Future<void> setTheme(AppTheme theme) =>
      _save(DeviceSettingsCompanion(theme: Value(theme.name)));

  Future<void> setLanguage(Language l) =>
      _save(DeviceSettingsCompanion(language: Value(l.code)));

  Future<void> setClosingReminder(bool on) =>
      _save(DeviceSettingsCompanion(closingReminder: Value(on)));

  Future<void> setUsageChoice(UsageChoice choice) =>
      _save(DeviceSettingsCompanion(usageChoice: Value(choice.name)));
}

/// This phone's look. Stored by name.
enum AppTheme { system, light, dark }

AppTheme themeOf(DeviceSettingsRow s) => AppTheme.values.firstWhere(
  (t) => t.name == s.theme,
  orElse: () => AppTheme.system,
);

/// May the app count how it is used. Stored by name.
enum UsageChoice { notAsked, yes, no }

/// Anything unreadable counts as not asked, so nothing is sent.
UsageChoice usageChoiceOf(DeviceSettingsRow s) => UsageChoice.values.firstWhere(
  (c) => c.name == s.usageChoice,
  orElse: () => UsageChoice.notAsked,
);

final lockRepoProvider = Provider<LockRepo>(
  (ref) => LockRepo(ref.watch(databaseProvider)),
);

final deviceSettingsProvider = StreamProvider<DeviceSettingsRow>(
  (ref) => ref.watch(lockRepoProvider).watch(),
);

/// The language chosen in Me. Anything that keeps words it worked out earlier
/// watches this, so [S] is already in the new language when it works them out
/// again. The app redraws every screen on a change (see main.dart).
final languageProvider = Provider<Language>((ref) {
  final code = ref.watch(
    deviceSettingsProvider.select((s) => s.value?.language),
  );
  return language = Language.of(code);
});
