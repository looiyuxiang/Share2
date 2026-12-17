import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/app/strings.dart';
import 'package:share2_money/data/lock_repo.dart';
import 'package:share2_money/features/backup/backup_screen.dart';
import 'package:share2_money/features/lock/biometrics.dart';
import 'package:share2_money/features/stall/sample_stall.dart';

import '../helpers.dart';

class FakeBiometrics implements Biometrics {
  FakeBiometrics({this.ok = true});
  final bool ok;
  int asked = 0;
  @override
  Future<bool> available() async => true;
  @override
  Future<bool> check(String reason) async {
    asked++;
    return ok;
  }
}

Future<void> enterPin(WidgetTester tester, String pin) async {
  for (final d in pin.split('')) {
    await tester.tap(find.text(d).last);
    await tester.pump();
  }
  await tester.tap(find.byIcon(Icons.check).last);
  await settle(tester);
}

Future<void> openMe(WidgetTester tester, String tile) async {
  await tapTab(tester, S.tabMe);
  await tapText(tester, tile);
}

void main() {
  testWidgets('set a PIN; away 2 minutes and it is asked again', (
    tester,
  ) async {
    var t = testNow;
    await pumpApp(tester, clock: () => t);
    await openMe(tester, S.appLock);
    expect(find.text(S.lockWhy), findsOneWidget);
    await tapText(tester, S.setPin);

    expect(find.text(S.choosePin), findsOneWidget);
    await enterPin(tester, '12');
    expect(find.text(S.pinLength), findsOneWidget);
    await enterPin(tester, '1234');
    expect(find.text(S.repeatPin), findsOneWidget);
    await enterPin(tester, '1235');
    expect(find.text(S.pinsDiffer), findsOneWidget);
    expect(find.text(S.choosePin), findsOneWidget);
    await enterPin(tester, '1234');
    await enterPin(tester, '1234');
    expect(find.text(S.pinSaved), findsOneWidget);
    expect(find.text(S.lockOn), findsOneWidget);
    // Setting it doesn't lock you out on the spot.
    expect(find.text(S.enterPin), findsNothing);

    // A quick look at another app: no PIN.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    t = t.add(const Duration(seconds: 30));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settle(tester);
    expect(find.text(S.enterPin), findsNothing);

    // Away longer: locked, and the screen behind is hidden.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    t = t.add(const Duration(minutes: 3));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settle(tester);
    expect(find.text(S.enterPin), findsOneWidget);
    expect(find.text(S.lockOn), findsNothing);

    await enterPin(tester, '9999');
    expect(find.text(S.wrongPin), findsOneWidget);
    await enterPin(tester, '1234');
    // Back where you were.
    expect(find.text(S.enterPin), findsNothing);
    expect(find.text(S.lockOn), findsOneWidget);
  });

  testWidgets('a locked app opens with the PIN, and the lock can go', (
    tester,
  ) async {
    await pumpApp(
      tester,
      seed: (repo) => LockRepo(repo.db).setPin('2468'),
    );
    expect(find.text(S.enterPin), findsOneWidget);
    expect(find.text(S.setUpStall), findsNothing);
    await tapText(tester, S.forgotPinTitle);
    expect(find.text(S.forgotPin), findsOneWidget);
    await enterPin(tester, '2468');
    expect(find.text(S.setUpStall), findsOneWidget);

    await openMe(tester, S.appLock);
    await tapText(tester, S.turnOffLock);
    expect(find.text(S.enterOldPin), findsOneWidget);
    await enterPin(tester, '1111');
    expect(find.text(S.wrongPin), findsOneWidget);
    await enterPin(tester, '2468');
    expect(find.text(S.lockOff), findsOneWidget);
    expect(find.text(S.setPin), findsOneWidget);
  });

  testWidgets('fingerprint unlocks; the PIN still works if it fails', (
    tester,
  ) async {
    final yes = FakeBiometrics();
    await pumpApp(
      tester,
      seed: (repo) async {
        await LockRepo(repo.db).setPin('2468');
        await LockRepo(repo.db).setFingerprint(true);
      },
      overrides: [biometricsProvider.overrideWithValue(yes)],
    );
    expect(yes.asked, 1);
    expect(find.text(S.enterPin), findsNothing);
    expect(find.text(S.setUpStall), findsOneWidget);
  });

  testWidgets('a failed fingerprint leaves the PIN', (tester) async {
    final no = FakeBiometrics(ok: false);
    await pumpApp(
      tester,
      seed: (repo) async {
        await LockRepo(repo.db).setPin('2468');
        await LockRepo(repo.db).setFingerprint(true);
      },
      overrides: [biometricsProvider.overrideWithValue(no)],
    );
    expect(find.text(S.enterPin), findsOneWidget);
    await tapText(tester, S.unlockFingerprint);
    expect(no.asked, 2);
    await enterPin(tester, '2468');
    expect(find.text(S.setUpStall), findsOneWidget);
  });

  testWidgets('make a backup, restore it, export CSV', (tester) async {
    final saved = <String, Uint8List>{};
    Uint8List? pick;
    await pumpApp(
      tester,
      seed: (repo) => loadSampleStall(repo, testNow),
      overrides: [
        fileSaverProvider.overrideWithValue((name, bytes, mime) async {
          saved[name] = bytes;
          return true;
        }),
        backupPickerProvider.overrideWithValue(
          () async => pick == null ? null : (name: 'x', bytes: pick),
        ),
      ],
    );
    await openMe(tester, S.backupTitle);
    expect(find.text(S.noBackupYet), findsOneWidget);
    await tapText(tester, S.makeBackup);
    expect(find.text(S.backupSaved), findsOneWidget);
    expect(saved.keys, ['share2-money-backup-2026-12-16.json']);
    expect(find.text(S.lastBackup('Wed 16 Dec 2026, 7:00 PM')), findsOneWidget);
    await letSnackBarGo(tester);

    // Not a backup: nothing changes.
    pick = Uint8List.fromList(utf8.encode('Date,Description\n'));
    await tapText(tester, S.restoreBackup);
    expect(find.text(S.notBackup), findsOneWidget);
    await letSnackBarGo(tester);

    pick = saved.values.first;
    await tapText(tester, S.restoreBackup);
    expect(
      find.textContaining('Restore the backup made Wed 16 Dec 2026, 7:00 PM?'),
      findsOneWidget,
    );
    await tapText(tester, S.restore);
    expect(find.text(S.restored), findsOneWidget);
    await letSnackBarGo(tester);

    await tapText(tester, S.exportCsv);
    await tapText(tester, S.exportNights);
    expect(find.text(S.exportSaved), findsOneWidget);
    final bytes = saved['share2-money-stall-nights-2026-12-16.csv']!;
    // A UTF-8 BOM first, so Excel reads it right.
    expect(bytes.take(3), [0xEF, 0xBB, 0xBF]);
    final csv = utf8.decode(bytes.sublist(3));
    expect(csv, startsWith('Night,Places,Sold,'));
    expect(csv.split('\r\n').length, greaterThan(5));
  });
}
