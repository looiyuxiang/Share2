import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/data/database.dart';
import 'package:share2_money/data/stall_repo.dart';
import 'package:share2_money/features/stall/sample_stall.dart';
import 'package:share2_money/features/stall/stall_book.dart';
import 'package:share2_money/money/dates.dart';
import 'package:share2_money/money/stall.dart';

void main() {
  late AppDatabase db;
  late StallRepo repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = StallRepo(db);
  });
  tearDown(() => db.close());

  Future<StallBook> book() async => StallBook.from(await repo.load());

  Future<int> setUpStall() async {
    await repo.saveSetup(
      stallName: 'Matcha Kita',
      product: 'Matcha',
      places: const [PlaceDraft(name: 'Taman Melati', feeSen: 1500)],
    );
    return (await repo.load()).places.single.id;
  }

  test(
    'setup saves the profile and places; removed places are archived',
    () async {
      final placeId = await setUpStall();
      var s = await repo.load();
      expect(s.profile.stallSetUp, isTrue);
      expect(s.profile.stallName, 'Matcha Kita');
      expect(s.places.single.feeSen, 1500);

      await repo.saveSetup(
        stallName: 'Matcha Kita',
        product: 'Matcha',
        places: const [PlaceDraft(name: 'Setia Jaya', feeSen: 2000)],
      );
      s = await repo.load();
      expect(s.activePlaces.map((p) => p.name), ['Setia Jaya']);
      expect(s.place(placeId)!.archived, isTrue); // kept for old nights
    },
  );

  test('start, pack up, untung with working', () async {
    final placeId = await setUpStall();
    final night = day(2026, 12, 15);
    final id = await repo.startStall(
      night: night,
      placeId: placeId,
      floatStartSen: 5000,
      feeSen: 1500,
      now: DateTime(2026, 12, 15, 18),
    );
    expect((await book()).openStalls.single.id, id);

    await repo.packUp(
      stallId: id,
      floatEndSen: 32050,
      sold: 40,
      feeSen: 1500,
      cashForSuppliesSen: 1200,
      cashTakenSen: 2000,
      now: DateTime(2026, 12, 15, 23),
    );
    await repo.addQr(
      at: DateTime(2026, 12, 15, 20),
      sen: 2500,
      moneyIn: true,
      source: 'hand',
      decision: 'business',
    );
    final b = await book();
    expect(b.openStalls, isEmpty);
    final n = b.night(night)!;
    // Same numbers as the HTML dayCalc check in step 1.
    expect(n.cashSales, 30250);
    expect(n.profit, 32750 - 2700);
    expect(
      n.working,
      'Profit RM300.50 = cash RM302.50 + QR RM25.00 − costs RM27.00',
    );
    expect(b.placeName(n.stalls.single.entry.placeId), 'Taman Melati');
  });

  test(
    'packing up after midnight: the night stays where it started (bug 1)',
    () async {
      await setUpStall();
      final id = await repo.startStall(
        night: day(2026, 12, 15),
        placeId: null,
        floatStartSen: 5000,
        feeSen: 0,
        now: DateTime(2026, 12, 15, 19),
      );
      // A customer pays at 12:20am: it belongs to the night of the 15th.
      await repo.addQr(
        at: DateTime(2026, 12, 16, 0, 20),
        sen: 800,
        moneyIn: true,
        source: 'hand',
        guess: 'business',
      );
      // Still open on the 16th, so it stays on Tonight.
      expect((await book()).openStalls.single.id, id);

      await repo.packUp(
        stallId: id,
        floatEndSen: 15000,
        sold: 0,
        feeSen: 0,
        cashForSuppliesSen: 0,
        cashTakenSen: 0,
        now: DateTime(2026, 12, 16, 0, 30),
      );
      final b = await book();
      expect(b.night(day(2026, 12, 15))!.profit, 10000 + 800);
      expect(b.night(day(2026, 12, 16)), isNull);
    },
  );

  test(
    '"Not selling" keeps the stall records and can be undone (bug 5)',
    () async {
      await setUpStall();
      final night = day(2026, 12, 10);
      final id = await repo.startStall(
        night: night,
        placeId: null,
        floatStartSen: 0,
        feeSen: 1000,
        now: DateTime(2026, 12, 10, 18),
      );
      await repo.packUp(
        stallId: id,
        floatEndSen: 9000,
        sold: 0,
        feeSen: 1000,
        cashForSuppliesSen: 0,
        cashTakenSen: 0,
        now: DateTime(2026, 12, 10, 23),
      );
      await repo.addQr(
        at: DateTime(2026, 12, 10, 12),
        sen: 3000,
        moneyIn: false,
        source: 'hand',
        decision: 'business',
      );

      await repo.setResting(night, true);
      var b = await book();
      expect(b.rows[night], hasLength(1)); // still saved
      expect(b.night(night)!.stalls, isEmpty);
      expect(
        b.night(night)!.profit,
        -3000,
      ); // ice paid by QR still counts (bug 2)

      await repo.setResting(night, false);
      b = await book();
      expect(b.night(night)!.profit, 9000 - 1000 - 3000);
    },
  );

  test('stock is shared across the selling nights through the book', () async {
    await setUpStall();
    for (final d in [1, 2, 4]) {
      final id = await repo.startStall(
        night: day(2026, 12, d),
        placeId: null,
        floatStartSen: 0,
        feeSen: 0,
        now: DateTime(2026, 12, d, 18),
      );
      await repo.packUp(
        stallId: id,
        floatEndSen: 10000,
        sold: 0,
        feeSen: 0,
        cashForSuppliesSen: 0,
        cashTakenSen: 0,
        now: DateTime(2026, 12, d, 23),
      );
    }
    await repo.setResting(day(2026, 12, 3), true);
    await repo.addStock(
      name: 'Matcha',
      bought: day(2026, 12, 2),
      costSen: 10000,
      nights: 3,
    );
    final b = await book();
    expect(b.night(day(2026, 12, 1))!.stockSen, 0);
    expect(b.night(day(2026, 12, 2))!.stockSen, 3334);
    expect(b.night(day(2026, 12, 4))!.stockSen, 3333);
    expect(b.spread.nightsUsed.values.single, 2);
    expect(b.stockInUse.single.name, 'Matcha');
  });

  test('payments to check: undecided and not guessed business', () async {
    await setUpStall();
    await repo.addQr(
      at: DateTime(2026, 12, 5, 20),
      sen: 5000,
      moneyIn: true,
      source: 'hand',
      guess: 'unsure',
    );
    final q = await repo.addQr(
      at: DateTime(2026, 12, 5, 21),
      sen: 800,
      moneyIn: true,
      source: 'hand',
      guess: 'personal',
    );
    var b = await book();
    expect(b.toCheck(), hasLength(2));
    expect(b.night(day(2026, 12, 5)), isNull); // nothing counted yet

    await repo.decideQr(q, 'business');
    b = await book();
    expect(b.toCheck(), hasLength(1));
    expect(b.night(day(2026, 12, 5))!.qrIn, 800);
  });

  group('sample stall', () {
    final now = DateTime(2026, 12, 17, 12);

    test('fills about 8 weeks and clears without a trace', () async {
      await loadSampleStall(repo, now);
      var s = await repo.load();
      expect(s.profile.stallSetUp, isTrue);
      expect(s.hasSample, isTrue);
      final b = StallBook.from(s);
      final m = stallMonth(b.nights.values);
      expect(m.nights, greaterThan(25));
      expect(m.profit, greaterThan(0));
      expect(b.toCheck(), hasLength(1));
      expect(b.stockInUse, isNotEmpty);
      expect(rankSpots(b.nights.values), hasLength(3));
      expect(b.nights.values.where((n) => n.resting), hasLength(1));

      expect(s.restingNights, hasLength(1));

      await repo.clearSample();
      s = await repo.load();
      expect(s.hasSample, isFalse);
      expect(s.stalls, isEmpty);
      expect(s.profile.stallSetUp, isFalse);
      expect(s.restingNights, isEmpty); // the rained-out night goes too
    });

    test('keeps a rest night you marked yourself', () async {
      await loadSampleStall(repo, now);
      final sampleRest = (await repo.load()).restingNights.single;
      // You mark that night and another one "Not selling" yourself.
      await repo.setResting(parseNightKey(sampleRest), true);
      await repo.setResting(day(2026, 12, 2), true);
      await repo.clearSample();
      expect((await repo.load()).restingNights, {sampleRest, '2026-12-02'});

      // And loading the sample never takes over a night you marked.
      await loadSampleStall(repo, now);
      await repo.clearSample();
      expect((await repo.load()).restingNights, {sampleRest, '2026-12-02'});
    });

    test('is the same each time for the same day', () async {
      await loadSampleStall(repo, now);
      final a = stallMonth(
        StallBook.from(await repo.load()).nights.values,
      ).profit;
      await loadSampleStall(repo, now);
      final b = stallMonth(
        StallBook.from(await repo.load()).nights.values,
      ).profit;
      expect(a, b);
    });

    test('never touches your own stall', () async {
      final placeId = await setUpStall();
      final id = await repo.startStall(
        night: day(2026, 12, 16),
        placeId: placeId,
        floatStartSen: 0,
        feeSen: 0,
        now: DateTime(2026, 12, 16, 18),
      );
      await loadSampleStall(repo, now);
      var s = await repo.load();
      expect(s.profile.stallName, 'Matcha Kita'); // not replaced

      // Your night at a sample place keeps that place.
      final samplePlace = s.places.firstWhere((p) => p.sample);
      await repo.updateStall(
        s.stalls
            .firstWhere((x) => x.id == id)
            .copyWith(placeId: Value(samplePlace.id)),
      );
      await repo.clearSample();
      s = await repo.load();
      expect(s.profile.stallSetUp, isTrue);
      expect(s.stalls.single.id, id);
      expect(s.place(samplePlace.id), isNotNull);
      expect(s.places.where((p) => p.sample), isEmpty);
    });
  });
}
