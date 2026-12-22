import 'package:drift/drift.dart';

import '../../app/strings.dart';
import '../../data/database.dart';
import '../../data/stall_repo.dart';
import '../../money/dates.dart';

/// A made-up matcha stall over the last 8 weeks, so a new seller can see
/// how the app works. Every row is marked sample and can be cleared.
/// The same day always gives the same sample.
Future<void> loadSampleStall(StallRepo repo, DateTime now) async {
  final db = repo.db;
  var seed = 23;
  int rnd(int lo, int hi) {
    seed = (seed * 16807) % 2147483647;
    return lo + seed % (hi - lo + 1);
  }

  final today = nightDateFor(now);
  await db.transaction(() async {
    await repo.clearSample();
    final existing = await (db.select(
      db.profiles,
    )..where((p) => p.id.equals(1))).getSingleOrNull();
    if (existing == null || !existing.stallSetUp) {
      await db
          .into(db.profiles)
          .insertOnConflictUpdate(
            ProfilesCompanion(
              id: const Value(1),
              stallName: Value(S.sampleStallName),
              product: const Value('Matcha'),
              stallSetUp: const Value(true),
              sample: const Value(true),
            ),
          );
    }

    Future<int> place(String name, int fee, int days) => db
        .into(db.places)
        .insert(
          PlacesCompanion.insert(
            name: name,
            feeSen: Value(fee),
            days: Value(days),
            closesAt: const Value(23 * 60),
            sample: const Value(true),
          ),
        );
    // Jadual bits: Tuesday 2 + Sunday 64, Thursday 8, Saturday 32.
    final taman = await place('Pasar Malam Taman Melati', 1500, 2 + 64);
    final setia = await place('Pasar Malam Setia Jaya', 2000, 8);
    final bukit = await place('Pasar Malam Bukit Indah', 2500, 32);
    // Weekday (Mon = 1) → place and how busy it is.
    final plan = {
      2: (taman, 1500, 1),
      4: (setia, 2000, 2),
      6: (bukit, 2500, 3),
      7: (taman, 1500, 2),
    };

    var rested = false;
    for (var back = 56; back >= 1; back--) {
      final d = addDays(today, -back);
      final p = plan[d.weekday];
      if (p == null) continue;
      if (!rested && back <= 17) {
        rested = true;
        await repo.addSampleRestNight(d); // rained out
        continue;
      }
      final (placeId, fee, busy) = p;
      final sold = rnd(20, 30) + busy * rnd(6, 14);
      final sales = sold * 800; // RM8.00 a cup
      final qrShare = rnd(35, 55);
      final qrTotal = sales * qrShare ~/ 100;
      final supplies = rnd(3, 8) * 100;
      final taken = rnd(0, 3) == 0 ? 2000 : 0;
      final floatStart = 5000;
      final floatEnd = floatStart + (sales - qrTotal) - supplies - taken;
      final start = DateTime(d.year, d.month, d.day, 17, 30);
      await db
          .into(db.stalls)
          .insert(
            StallsCompanion.insert(
              night: nightKey(d),
              placeId: Value(placeId),
              floatStartSen: floatStart,
              floatEndSen: Value(floatEnd),
              sold: Value(sold),
              feeSen: Value(fee),
              cashForSuppliesSen: Value(supplies),
              cashTakenSen: Value(taken),
              startedAt: start,
              packedAt: Value(start.add(const Duration(hours: 5, minutes: 30))),
              sample: const Value(true),
            ),
          );
      // QR sales in RM8 to RM24 payments through the night. Late ones can
      // run past midnight; they still count toward this night.
      var left = qrTotal;
      var minute = 0;
      while (left > 0) {
        final amt = left < 2400 ? left : rnd(1, 3) * 800;
        minute += rnd(4, 20);
        await repo.addQr(
          at: start.add(Duration(minutes: 30 + minute)),
          sen: amt,
          moneyIn: true,
          source: 'sample',
          description: 'DuitNow QR payment received',
          guess: 'business',
          guessReason: 'Small QR payment, looks like a customer',
          sample: true,
        );
        left -= amt;
      }
      if (back % 9 == 0) {
        await repo.addQr(
          at: start.add(const Duration(minutes: 10)),
          sen: 2500,
          moneyIn: false,
          source: 'sample',
          description: 'Kedai Ais Batu Ah Seng',
          guess: 'business',
          guessReason: 'Looks like stock or supplies for the stall',
          sample: true,
        );
      }
    }
    // One payment the seller still has to check.
    final last = addDays(today, -1);
    await repo.addQr(
      at: DateTime(last.year, last.month, last.day, 20, 15),
      sen: 5000,
      moneyIn: true,
      source: 'sample',
      description: 'Transfer from Aiman',
      guess: 'unsure',
      guessReason: 'Not sure, please decide',
      sample: true,
    );

    Future<void> stock(String name, int back, int cost, int nights) => db
        .into(db.stockBuys)
        .insert(
          StockBuysCompanion.insert(
            name: name,
            bought: nightKey(addDays(today, -back)),
            costSen: cost,
            nights: nights,
            sample: const Value(true),
          ),
        );
    for (final back in [56, 40, 25, 10]) {
      await stock(S.samplePowder, back, 18000, 8);
      await stock(S.sampleMilk, back, 9000, 8);
    }
    await stock(S.sampleCups, 56, 15000, 20);
    await stock(S.sampleCups, 20, 15000, 20);
  });
}
