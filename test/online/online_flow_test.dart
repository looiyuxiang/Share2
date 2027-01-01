import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/app/strings.dart';
import 'package:share2_money/data/database.dart';
import 'package:share2_money/features/common/photo_text.dart';
import 'package:share2_money/online/online_repo.dart';
import 'package:share2_money/online/online_saver.dart';

import '../helpers.dart';
import 'fake_server.dart';

void main() {
  late FakeServer server;
  setUp(() => server = FakeServer());

  List<Override> web() => [
    canSaveOnlineProvider.overrideWithValue(true),
    canReadPhotosProvider.overrideWithValue(false),
    onlineRepoProvider.overrideWith(
      (ref) => server.repo(ref.watch(databaseProvider)),
    ),
  ];

  Future<void> type(WidgetTester tester, String label, String text) async {
    await scrollTo(tester, field(label));
    await tester.enterText(field(label), text);
    await tester.pump();
  }

  /// Past the wait after a change.
  Future<void> letSave(WidgetTester tester) async {
    await tester.pump(saveAfter);
    await settle(tester);
  }

  testWidgets('on a phone there is no online saving', (tester) async {
    await pumpApp(
      tester,
      seed: (r) => r.db
          .into(r.db.profiles)
          .insert(const ProfilesCompanion(stallSetUp: Value(true))),
    );
    expect(find.text(S.onlineCard), findsNothing);
    await tapTab(tester, S.tabMe);
    expect(find.text(S.onlineTitle), findsNothing);
  });

  for (final (lang, scale) in [
    (Language.english, 1.0),
    (Language.malay, 2.0),
    (Language.chinese, 2.0),
  ]) {
    testWidgets('make an account, saved by itself, sign out, back in '
        '(${lang.code}, text x$scale)', (tester) async {
      addTearDown(() => language = Language.english);
      final db = await pumpApp(
        tester,
        textScale: scale,
        narrow: scale > 1,
        overrides: web(),
        seed: (r) async {
          await r.db
              .into(r.db.profiles)
              .insert(
                ProfilesCompanion.insert(
                  stallName: const Value('Satay Kak Yah'),
                  stallSetUp: const Value(true),
                ),
              );
          await r.db
              .into(r.db.deviceSettings)
              .insert(
                DeviceSettingsCompanion.insert(language: Value(lang.code)),
              );
        },
      );
      await tapText(tester, S.onlineCard);
      await tapText(tester, S.makeAccount);

      // Nothing is sent while something is missing.
      await type(tester, S.accountName, 'ab');
      await type(tester, S.password, 'short');
      await tapText(tester, S.makeAccount);
      expect(server.proofs, isEmpty);
      await scrollTo(tester, find.text(S.accountNameShort));

      await type(tester, S.accountName, '012-345 6789');
      await type(tester, S.password, 'password1');
      await tapText(tester, S.makeAccount);
      expect(find.text(S.writeCodeDown), findsOneWidget);
      await pressBack(tester); // The code can't be skipped by mistake.
      expect(find.text(S.writeCodeDown), findsOneWidget);
      await tapText(tester, S.codeWritten);
      expect(find.text(S.savedOnline), findsOneWidget);
      expect(server.revision, 1);

      // A change saves by itself.
      await tester.runAsync(
        () => db.into(db.places).insert(PlacesCompanion.insert(name: 'Kepong')),
      );
      await letSave(tester);
      expect(server.revision, 2);

      // The stall tab has nothing left to say.
      await pressBack(tester);
      expect(find.text(S.onlineCard), findsNothing);

      await tapTab(tester, S.tabMe);
      await tapText(tester, S.onlineTitle);
      await tapText(tester, S.signOut);
      await tester.tap(find.widgetWithText(TextButton, S.signOut));
      await settle(tester);
      expect(await tester.runAsync(() => db.select(db.places).get()), isEmpty);

      await tapText(tester, S.haveAccount);
      await type(tester, S.accountName, '0123456789');
      await type(tester, S.password, 'wrong password');
      await tapText(tester, S.signIn);
      expect(find.text(S.wrongSignIn), findsOneWidget);
      await type(tester, S.password, 'password1');
      await tapText(tester, S.signIn);
      expect(find.text(S.savedOnline), findsOneWidget);
      expect(
        (await tester.runAsync(() => db.select(db.places).get()))!.single.name,
        'Kepong',
      );
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 5));
    });
  }

  testWidgets('no internet: says so, then saves by itself', (tester) async {
    final db = await pumpApp(tester, overrides: web());
    await tester.runAsync(() => server.repo(db).signUp('kakyah', 'password1'));
    server.offline = true;
    await tester.runAsync(
      () => db.into(db.places).insert(PlacesCompanion.insert(name: 'Kepong')),
    );
    await letSave(tester);
    await tapTab(tester, S.tabMe);
    await tapText(tester, S.onlineTitle);
    expect(find.text(S.noInternet), findsOneWidget);
    await tapText(tester, S.signOut);
    await tester.tap(find.widgetWithText(TextButton, S.signOut));
    await settle(tester);
    expect(find.text(S.signOutNotSaved), findsOneWidget);
    server.offline = false;
    await tester.pump(retryAfter);
    await settle(tester);
    expect(find.text(S.savedOnline), findsOneWidget);
    expect(server.revision, 1);
  });

  testWidgets('two copies: shows what each has, and uses the one picked', (
    tester,
  ) async {
    late OnlineRepo mine;
    final db = await pumpApp(
      tester,
      overrides: web(),
      seed: (r) async {
        final repo = mine = server.repo(r.db);
        await repo.signUp('kakyah', 'password1');
        await r.db
            .into(r.db.stallNights)
            .insert(StallNightsCompanion.insert(night: '2026-12-01'));
        await repo.sync();
        // Another device saved since, and this one changed too.
        final there = server.saves[1]!;
        server.saves[++server.revision] = (
          data: there.data,
          hash: 'f' * 64,
          kept: false,
        );
        await r.db
            .into(r.db.places)
            .insert(PlacesCompanion.insert(name: 'Only here'));
      },
    );
    await letSave(tester);
    await tapTab(tester, S.tabMe);
    await tapText(tester, S.onlineChooseCard);
    expect(find.text(S.chooseTitle), findsOneWidget);
    final use = find.text(S.useThis);
    expect(use, findsNWidgets(2));
    await tester.tap(use.first);
    await settle(tester);
    expect(find.text(S.chooseTitle), findsNothing);
    expect(
      (await tester.runAsync(() => db.select(db.places).get()))!.single.name,
      'Only here',
    );
    expect((await tester.runAsync(mine.account))!.revision, 3);
    // Older saves: the one not picked is there.
    await letSnackBarGo(tester);
    await tapText(tester, S.olderSaves);
    expect(find.byIcon(Icons.chevron_right), findsNWidgets(2));
    // A new save while the list is open adds to it.
    await tester.runAsync(
      () => db.into(db.places).insert(PlacesCompanion.insert(name: 'More')),
    );
    await letSave(tester);
    expect(find.byIcon(Icons.chevron_right), findsNWidgets(3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('delete all records deletes the online copies too', (
    tester,
  ) async {
    final db = await pumpApp(tester, overrides: web());
    await tester.runAsync(() async {
      await server.repo(db).signUp('kakyah', 'password1');
      await db.into(db.places).insert(PlacesCompanion.insert(name: 'Kepong'));
    });
    await letSave(tester);
    expect(server.saves, hasLength(1));
    await tapTab(tester, S.tabMe);
    await tapText(tester, S.yourData);
    expect(find.text(S.dataFacts.first), findsNothing);
    await tapText(tester, S.deleteAll);
    await scrollTo(tester, find.byType(OutlinedButton));
    await tester.tap(find.byType(OutlinedButton));
    await settle(tester);
    expect(find.text(S.deleteAllAskWeb), findsOneWidget);
    await tester.tap(find.text(S.deleteEverything));
    await settle(tester);
    expect(server.saves, isEmpty);
    expect(await tester.runAsync(() => db.select(db.places).get()), isEmpty);
    await letSave(tester);
    expect(server.saves, isEmpty);
  });

  testWidgets('split bill in a browser starts with typing, not a photo', (
    tester,
  ) async {
    await pumpApp(tester, overrides: web());
    await openAdd(tester, S.addSplitBill);
    expect(find.text(S.scanReceipt), findsNothing);
    expect(find.text(S.photoOnlyInApp), findsOneWidget);
    expect(find.text(S.typeItems), findsOneWidget);
  });
}
