import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/app/strings.dart';
import 'package:share2_money/data/backup.dart';
import 'package:share2_money/data/lock_repo.dart';
import 'package:share2_money/data/stall_repo.dart';
import 'package:share2_money/features/backup/backup_screen.dart';
import 'package:share2_money/features/stall/sample_stall.dart';

import '../helpers.dart';
import 'accessibility_test.dart' show meetsAndroidRules;

/// Sells and packs up on each of these December days.
Future<void> sellOn(StallRepo repo, Iterable<int> days) async {
  await repo.saveSetup(stallName: 'Matcha Kita', product: '', places: const []);
  for (final d in days) {
    final at = DateTime(2026, 12, d, 19);
    final id = await repo.startStall(
      night: DateTime(2026, 12, d),
      placeId: null,
      floatStartSen: 5000,
      feeSen: 0,
      now: at,
    );
    await repo.packUp(
      stallId: id,
      floatEndSen: 15000,
      qrTotalSen: 0,
      cashForSuppliesSen: 0,
      feeFromBox: false,
      goodsCostSen: 0,
      now: at.add(const Duration(hours: 4)),
    );
  }
}

void main() {
  tearDown(() => language = Language.english);

  testWidgets('first open: the language is picked before the setup', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester);
    await meetsAndroidRules(tester);
    await tapText(tester, '中文');
    expect(find.text('每晚是赚还是亏'), findsOneWidget);
    await tapText(tester, 'Bahasa Melayu');
    expect(language, Language.malay);
    expect(find.text(S.setUpStall), findsOneWidget);
    await meetsAndroidRules(tester);

    // Once the stall is set up, the choice is only in Me.
    await tapText(tester, S.setUpStall);
    await tester.enterText(field(S.stallNameLabel), 'Matcha Kita');
    await tapText(tester, S.save);
    expect(find.byType(ChoiceChip), findsNothing);
    expect(language, Language.malay);
    semantics.dispose();
  });

  testWidgets('first open fits at 200% text on a small phone', (tester) async {
    await pumpApp(tester, textScale: 2, narrow: true);
    for (final l in Language.values) {
      await tapText(tester, l.ownName);
      expect(tester.takeException(), isNull, reason: l.name);
    }
  });

  testWidgets('5 nights with no backup: one line on Stall, gone after one', (
    tester,
  ) async {
    await pumpApp(
      tester,
      seed: (repo) => sellOn(repo, [11, 12, 13, 14, 15]),
      overrides: [fileSaverProvider.overrideWithValue((_, _, _) async => true)],
    );
    await tapText(tester, S.backupDue(5));
    await tapText(tester, S.makeBackup);
    await letSnackBarGo(tester);
    await pressBack(tester);
    expect(find.text(S.startSelling), findsOneWidget); // back on Stall
    expect(find.text(S.backupDue(5)), findsNothing);
  });

  testWidgets('4 nights, or nights already backed up: no line', (tester) async {
    await pumpApp(
      tester,
      seed: (repo) async {
        await sellOn(repo, [10, 11, 12, 13, 14, 15]);
        // Backed up after packing up at 1am: that night is in the file.
        await LockRepo(repo.db).markBackup(DateTime(2026, 12, 12, 1));
      },
    );
    expect(find.text(S.startSelling), findsOneWidget);
    expect(find.byIcon(Icons.save_alt), findsNothing);
  });

  testWidgets('the sample stall never asks for a backup', (tester) async {
    await pumpApp(tester, seed: (repo) => loadSampleStall(repo, testNow));
    expect(find.byIcon(Icons.save_alt), findsNothing);
  });

  testWidgets('restoring on a new phone counts as backed up', (tester) async {
    late String file;
    await pumpApp(
      tester,
      seed: (repo) async {
        await sellOn(repo, [11, 12, 13, 14, 15]);
        file = await makeBackup(repo.db, testNow);
      },
      overrides: [
        backupPickerProvider.overrideWithValue(
          () async =>
              (name: 'b.json', bytes: Uint8List.fromList(utf8.encode(file))),
        ),
      ],
    );
    await tapText(tester, S.backupDue(5));
    await tapText(tester, S.restoreBackup);
    await tapText(tester, S.restore);
    await letSnackBarGo(tester);
    await pressBack(tester);
    expect(find.text(S.backupDue(5)), findsNothing);
  });
}
