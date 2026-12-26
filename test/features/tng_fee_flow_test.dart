import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/app/strings.dart';
import 'package:share2_money/data/backup.dart';
import 'package:share2_money/data/database.dart';
import 'package:share2_money/data/stall_repo.dart';
import 'package:share2_money/features/stall/stall_book.dart';
import 'package:share2_money/money/dates.dart';
import 'package:share2_money/money/tng_fee.dart';

import '../helpers.dart';
import 'accessibility_test.dart' show meetsAndroidRules;

/// Packs up a stall on [night] with [qr] sen of QR money.
Future<int> sold(
  StallRepo repo,
  DateTime night,
  int qr, [
  TngAnswer? tng,
]) async {
  final id = await repo.startStall(
    night: night,
    placeId: null,
    floatStartSen: 5000,
    feeSen: 0,
    now: night.add(const Duration(hours: 18)),
  );
  await repo.packUp(
    stallId: id,
    floatEndSen: 15000,
    qrTotalSen: qr,
    cashForSuppliesSen: 0,
    feeFromBox: false,
    goodsCostSen: 0,
    tng: tng,
    now: night.add(const Duration(hours: 23)),
  );
  return id;
}

Future<void> setUpStall(StallRepo repo) => repo.saveSetup(
  stallName: 'Kuih Ani',
  product: 'Kuih',
  places: const [PlaceDraft(name: 'Taman Melati', feeSen: 0)],
);

const all = TngAnswer(TngPart.all), none = TngAnswer(TngPart.none);

void main() {
  tearDown(() => language = Language.english);

  group('the month', () {
    late AppDatabase db;
    late StallRepo repo;
    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repo = StallRepo(db);
    });
    tearDown(() => db.close());
    Future<StallBook> book() async => StallBook.from(await repo.load());

    test('adds only what was marked, in its own month', () async {
      await sold(repo, day(2026, 12, 31), 9900, all);
      await sold(repo, day(2027, 1, 2), 10000, all);
      await sold(repo, day(2027, 1, 3), 20000, none);
      await sold(
        repo,
        day(2027, 1, 4),
        30000,
        const TngAnswer(TngPart.part, 12000),
      );
      await sold(repo, day(2027, 1, 5), 40000);
      final m = (await book()).tngMonth(2027, 1);
      expect(m.collected, 10000 + 12000);
      expect(m.notMarked, {day(2027, 1, 5): 40000});
      expect((await book()).tngMonth(2026, 12).collected, 9900);
    });

    test('two stalls on one night share the QR total: counted once', () async {
      await sold(repo, day(2027, 1, 2), 10000, all);
      await sold(repo, day(2027, 1, 2), 25000, all);
      expect((await book()).tngMonth(2027, 1).collected, 25000);
    });

    test('"all" follows a QR total fixed later', () async {
      await sold(repo, day(2027, 1, 2), 10000, all);
      final s = (await repo.load()).stalls.single;
      await repo.updateStall(s, qrTotalSen: 12000);
      expect((await book()).tngMonth(2027, 1).collected, 12000);
    });

    test('the next night guesses the same, but never a part', () async {
      await sold(repo, day(2027, 1, 2), 10000, all);
      expect((await book()).tngGuess(day(2027, 1, 3))?.part, TngPart.all);
      expect((await book()).tngGuess(day(2027, 1, 1)), isNull);
      await sold(
        repo,
        day(2027, 1, 3),
        10000,
        const TngAnswer(TngPart.part, 100),
      );
      expect((await book()).tngGuess(day(2027, 1, 4)), isNull);
      expect((await book()).tngGuess(day(2027, 1, 3))?.sen, 100);
    });

    test('a rest-day mark and the TNG answer keep out of each other', () async {
      final night = day(2027, 1, 2);
      final id = await sold(repo, night, 10000, all);
      await repo.setResting(night, true);
      expect((await book()).tngMonth(2027, 1).collected, 0);
      await repo.setResting(night, false);
      expect((await book()).tngMonth(2027, 1).collected, 10000);
      await repo.setResting(night, true);
      await repo.deleteStall(id);
      final b = await book();
      expect(b.snap.tng, isEmpty);
      expect(b.isResting(night), isTrue);
    });

    test('a backup brings the answers back', () async {
      await sold(repo, day(2027, 1, 2), 10000, all);
      final file = await makeBackup(db, day(2027, 1, 3));
      await deleteAllRecords(db);
      expect((await book()).snap.tng, isEmpty);
      await restoreBackup(db, file);
      expect((await book()).tngMonth(2027, 1).collected, 10000);
    });
  });

  testWidgets('asked at pack up, remembered, and shown with the fee', (
    tester,
  ) async {
    final db = await pumpApp(
      tester,
      now: DateTime(2027, 1, 13, 19),
      seed: (repo) async {
        await setUpStall(repo);
        await sold(repo, day(2027, 1, 6), 390000, all);
        await sold(repo, day(2027, 1, 7), 5000);
      },
    );
    // Near RM4,000.00, Stall says so.
    expect(
      find.text(S.tngThisMonth('RM3,900.00', 'RM4,000.00')),
      findsOneWidget,
    );
    await tapText(tester, S.startSelling);
    await tapText(tester, S.packUp);
    await typeKeys(tester, '150');
    await tapText(tester, S.next);
    ChoiceChip chip(String label) =>
        tester.widget(find.widgetWithText(ChoiceChip, label));
    expect(chip(S.tngAll).selected, isTrue); // as last time

    // Part of it, first more than all the QR money.
    await typeKeys(tester, '300');
    await tapText(tester, S.tngPart);
    await typeKeys(tester, '350');
    await tapText(tester, S.save);
    expect(find.text('RM 300'), findsOneWidget); // the QR total is still there
    await tapText(tester, S.next);
    expect(find.text(S.tngTooMuch('RM350.00')), findsOneWidget);
    await tapText(tester, S.tngPartOf('RM350.00'));
    await typeKeys(tester, '200');
    await tapText(tester, S.save);
    await tapText(tester, S.next);
    await tapText(tester, S.nothingPaid);
    await tapText(tester, S.noGoods);
    // (150 − 50) + 300: the TNG answer never changes the profit.
    expect(find.text('RM400.00'), findsWidgets);
    await tapText(tester, S.done);

    // 3,900 + 200 = 4,100, over the limit.
    await tapText(tester, S.tngThisMonth('RM4,100.00', 'RM4,000.00'));
    expect(find.text(S.tngOver('RM4,000.00')), findsOneWidget);
    expect(find.text('RM4,100.00 × 0.5% = RM20.50'), findsOneWidget);
    expect(find.text('RM20.50'), findsNWidgets(2)); // the fee, and you pay
    expect(find.textContaining('Paid back by'), findsNothing);

    // The night with no answer: open it and mark it.
    await tapText(tester, S.tngNotMarked(1, 'RM50.00'));
    await tapText(tester, 'Thu 7 Jan');
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await settle(tester);
    await tapText(tester, S.tngNone);
    await tapText(tester, S.save);
    final snap = (await tester.runAsync(() => StallRepo(db).load()))!;
    expect(snap.tng['2027-01-07']?.part, TngPart.none);
    expect(snap.tng['2027-01-13']?.sen, 20000);
  });

  testWidgets('under the limit it shows the refund; December has no fee', (
    tester,
  ) async {
    await pumpApp(
      tester,
      now: DateTime(2027, 1, 13, 19),
      seed: (repo) async {
        await setUpStall(repo);
        await sold(repo, day(2026, 12, 6), 90000, all);
        await sold(repo, day(2027, 1, 6), 300000, all);
      },
    );
    // Not near the limit: nothing on Stall.
    expect(find.textContaining('TNG this month'), findsNothing);
    await openMore(tester, S.tngTitle);
    expect(find.text(S.tngLeft('RM1,000.00', 'RM4,000.00')), findsOneWidget);
    expect(find.text('RM3,000.00 × 0.5% = RM15.00'), findsOneWidget);
    expect(find.text(S.tngRefund('Sat 20 Feb')), findsOneWidget);
    expect(find.text('−RM15.00'), findsOneWidget);
    expect(find.text('RM0.00'), findsOneWidget);
    await tester.tap(find.byTooltip(S.prevMonth));
    await settle(tester);
    expect(find.text('RM900.00'), findsOneWidget);
    expect(find.text(S.tngNoFeeYet), findsOneWidget);
    expect(find.text(S.tngCost), findsNothing);
  });

  for (final l in Language.values) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('QR question and counter fit: ${l.code}, $scale', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        final db = await pumpApp(
          tester,
          narrow: true,
          textScale: scale,
          now: DateTime(2027, 1, 13, 19),
          seed: (repo) async {
            await setUpStall(repo);
            await sold(repo, day(2027, 1, 6), 410000, all);
            await sold(repo, day(2027, 1, 7), 5000);
          },
        );
        language = l;
        await tester.runAsync(
          () => db.customStatement(
            'INSERT OR REPLACE INTO device_settings (id, language) '
            "VALUES (1, '${l.code}')",
          ),
        );
        db.markTablesUpdated([db.deviceSettings]);
        await settle(tester);
        await tapText(tester, S.tngThisMonth('RM4,100.00', 'RM4,000.00'));
        await meetsAndroidRules(tester);
        await pressBack(tester);
        await tapText(tester, S.startSelling);
        await tapText(tester, S.packUp);
        await typeKeys(tester, '150');
        await tapText(tester, S.next);
        await scrollTo(tester, find.text(S.tngAsk));
        expect(find.text(S.tngAsk).hitTestable(), findsOneWidget);
        await meetsAndroidRules(tester);
        expect(tester.takeException(), isNull);
        semantics.dispose();
      });
    }
  }
}
