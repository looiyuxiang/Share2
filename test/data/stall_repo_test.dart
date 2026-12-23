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

  test(
    'pack up guesses: same place first, and stock already counted',
    () async {
      await repo.saveSetup(
        stallName: 'Ayam Kak Yah',
        product: 'Ayam',
        places: const [
          PlaceDraft(name: 'Taman Melati', feeSen: 1500),
          PlaceDraft(name: 'Setia Jaya', feeSen: 2000),
        ],
      );
      final [melati, setia] = (await repo.load()).places;
      Future<int> start(int d, Place p) => repo.startStall(
        night: day(2026, 12, d),
        placeId: p.id,
        floatStartSen: 10000,
        feeSen: p.feeSen,
        now: DateTime(2026, 12, d, 18),
      );
      Future<void> pack(int id, int d, {required bool box, int goods = 0}) =>
          repo.packUp(
            stallId: id,
            floatEndSen: 20000,
            qrTotalSen: 0,
            cashForSuppliesSen: 0,
            feeFromBox: box,
            goodsCostSen: goods,
            now: DateTime(2026, 12, d, 23),
          );

      final first = await start(15, melati);
      var b = await book();
      expect(b.feeFromBoxGuess(b.stall(first)!), isFalse); // never answered
      expect(b.lastGoodsCost(b.stall(first)!), isNull);
      await pack(first, 15, box: true, goods: 18200);

      final other = await start(16, setia);
      b = await book();
      expect(b.feeFromBoxGuess(b.stall(other)!), isTrue); // only one to go by
      await pack(other, 16, box: false, goods: 9000);

      final again = await start(22, melati);
      b = await book();
      expect(b.feeFromBoxGuess(b.stall(again)!), isTrue);
      expect(b.lastGoodsCost(b.stall(again)!), 18200);

      // Stock for 6 nights, bought today: its share is known before pack up.
      expect(b.stockOn(day(2026, 12, 22)), 0);
      await repo.addStock(
        name: 'Cawan',
        bought: day(2026, 12, 22),
        costSen: 21000,
        nights: 6,
      );
      b = await book();
      expect(b.stockOn(day(2026, 12, 22)), 3500);
      await pack(again, 22, box: true, goods: 10000);
      b = await book();
      expect(b.stockOn(day(2026, 12, 22)), 3500); // the same once packed up
      // 100.00 + 15.00 fee − (15.00 + 100.00 + 35.00)
      expect(b.night(day(2026, 12, 22))!.profit, -3500);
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
      qrTotalSen: 0,
      cashForSuppliesSen: 1200,
      feeFromBox: false,
      goodsCostSen: 0,
      now: DateTime(2026, 12, 15, 23),
    );
    await repo.updateStall(
      (await repo.load()).stalls.single.copyWith(sold: 40, cashTakenSen: 2000),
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
        qrTotalSen: 0,
        cashForSuppliesSen: 0,
        feeFromBox: false,
        goodsCostSen: 0,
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
        qrTotalSen: 0,
        cashForSuppliesSen: 0,
        feeFromBox: false,
        goodsCostSen: 0,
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
        qrTotalSen: 0,
        cashForSuppliesSen: 0,
        feeFromBox: false,
        goodsCostSen: 0,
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

  group('QR total typed at pack up', () {
    final night = day(2026, 12, 15);

    /// A night of RM50.00 → RM186.50 in the box, RM6.20 paid out of it.
    Future<int> packed({required int qrTotal, int hour = 18}) async {
      final id = await repo.startStall(
        night: night,
        placeId: null,
        floatStartSen: 5000,
        feeSen: 1500,
        now: DateTime(2026, 12, 15, hour),
      );
      await repo.packUp(
        stallId: id,
        floatEndSen: 18650,
        qrTotalSen: qrTotal,
        cashForSuppliesSen: 620,
        feeFromBox: false,
        goodsCostSen: 0,
        now: DateTime(2026, 12, 15, 23),
      );
      return id;
    }

    Future<void> pay(int sen, {int minute = 0, String source = 'hand'}) =>
        repo.addQr(
          at: DateTime(2026, 12, 15, 20, minute),
          sen: sen,
          moneyIn: true,
          source: source,
          guess: 'business',
        );

    test('counts in the profit, and is not a payment to check', () async {
      await packed(qrTotal: 840);
      final b = await book();
      final n = b.night(night)!;
      expect(n.cashSales, 14270); // 186.50 − 50.00 + 6.20
      expect(n.qrIn, 840);
      expect(n.costs, 2120); // 15.00 + 6.20
      expect(n.profit, 12990); // 142.70 + 8.40 − 21.20
      expect(b.snap.qr, isEmpty);
      expect(b.toCheck(), isEmpty);
      expect(b.snap.hasSample, isFalse);
    });

    test('screenshots added later are not counted on top', () async {
      await packed(qrTotal: 8400);
      await pay(5000, source: 'screenshot');
      await pay(3000, minute: 9, source: 'screenshot');
      final b = await book();
      expect(b.night(night)!.qrIn, 8400); // not 16400
      expect(
        b.qrIn(night).working,
        'QR RM84.00 = the total you typed. The 2 payments below (RM80.00) '
        'are already in it, so not added again.',
      );
      // More payments than the total: the payments are real, so they count.
      await pay(1000, minute: 20, source: 'screenshot');
      final more = await book();
      expect(more.night(night)!.qrIn, 9000); // 50 + 30 + 10
      expect(more.qrIn(night).working, startsWith('QR RM90.00 = the 3'));
    });

    test('payments added before pack up are inside the total', () async {
      await pay(800);
      await packed(qrTotal: 3000);
      expect((await book()).night(night)!.qrIn, 3000); // not 3800
    });

    test('a total that says nothing new is not kept', () async {
      await pay(800);
      await packed(qrTotal: 800);
      final b = await book();
      expect(b.snap.qrTotals, isEmpty);
      expect(b.night(night)!.qrIn, 800);
    });

    test('a new total replaces the old one, RM0.00 removes it', () async {
      final id = await packed(qrTotal: 840);
      final row = (await repo.load()).stalls.single;
      await repo.updateStall(row, qrTotalSen: 1000);
      expect((await book()).night(night)!.qrIn, 1000);
      await repo.updateStall(row.copyWith(sold: 9)); // QR not touched
      expect((await book()).night(night)!.qrIn, 1000);
      await repo.packUp(
        stallId: id,
        floatEndSen: 18650,
        qrTotalSen: 0,
        cashForSuppliesSen: 620,
        feeFromBox: false,
        goodsCostSen: 0,
        now: DateTime(2026, 12, 15, 23, 30),
      );
      expect((await book()).night(night)!.qrIn, 0);
    });

    test('two stalls share one total for the night', () async {
      await packed(qrTotal: 1000);
      await packed(qrTotal: 2500, hour: 19); // the whole night, both stalls
      final n = (await book()).night(night)!;
      expect(n.qrIn, 2500); // not 3500
      expect(n.stalls.map((s) => s.qrIn).reduce((a, b) => a + b), 2500);
    });

    test(
      'goes with the last stall of the night, hides on a rest day',
      () async {
        final a = await packed(qrTotal: 1000);
        final b = await packed(qrTotal: 2500, hour: 19);
        await repo.setResting(night, true);
        expect((await book()).night(night)!.qrIn, 0);
        await repo.setResting(night, false);
        await repo.deleteStall(a);
        expect((await book()).night(night)!.qrIn, 2500);
        await repo.deleteStall(b);
        expect((await book()).night(night), isNull);
      },
    );
  });

  group('what a new stall most likely needs', () {
    late List<int> places;
    setUp(() async {
      await repo.saveSetup(
        stallName: 'Matcha Kita',
        product: 'Matcha',
        places: const [
          PlaceDraft(name: 'Taman Melati', feeSen: 1500),
          PlaceDraft(name: 'Setia Jaya', feeSen: 2000),
          PlaceDraft(name: 'Bukit Indah', feeSen: 2500),
        ],
      );
      places = [for (final p in (await repo.load()).places) p.id];
    });

    Future<void> sold(int d, int place, {int float = 5000}) => repo.startStall(
      night: day(2026, 12, d),
      placeId: places[place],
      floatStartSen: float,
      feeSen: 0,
      now: DateTime(2026, 12, d, 18),
    );
    Future<(String?, int?)> guess(int d) async {
      final g = (await book()).startGuess(day(2026, 12, d));
      return (g.place?.name, g.floatSen);
    }

    test('first time: the first place, and no starting cash yet', () async {
      expect(await guess(16), ('Taman Melati', null));
    });

    test('the place of the same weekday, the cash of last time', () async {
      await sold(9, 1); // Wednesday
      await sold(12, 2, float: 8000); // Saturday
      expect(await guess(16), ('Setia Jaya', 8000)); // Wednesday
      expect(await guess(19), ('Bukit Indah', 8000)); // Saturday
      expect(await guess(17), ('Bukit Indah', 8000)); // Thursday: last place
    });

    test('another stall the same night: a place not used yet', () async {
      await sold(16, 0);
      expect(await guess(16), ('Setia Jaya', 5000));
      await sold(16, 1);
      await sold(16, 2);
      expect((await guess(16)).$1, isNotNull); // all used: still a place
    });

    test('a place taken off the list never comes up', () async {
      await sold(9, 1);
      await repo.saveSetup(
        stallName: 'Matcha Kita',
        product: 'Matcha',
        places: [PlaceDraft(id: places[2], name: 'Bukit Indah', feeSen: 2500)],
      );
      expect(await guess(16), ('Bukit Indah', 5000));
    });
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
