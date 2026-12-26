import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../money/dates.dart';
import '../money/jadual.dart';
import '../money/tng_fee.dart';
import 'database.dart';
import 'qr_rules.dart';

/// Everything the Stall side needs, read in one go.
class StallSnapshot {
  const StallSnapshot({
    required this.profile,
    required this.places,
    required this.stalls,
    required this.restingNights,
    this.restReasons = const {},
    required this.qr,
    required this.stock,
    this.qrTotals = const {},
    this.tng = const {},
  });

  final Profile profile;
  final List<Place> places;
  final List<Stall> stalls;
  final Set<String> restingNights;

  /// Why each resting night was rested, by night key. Missing = no reason.
  final Map<String, String> restReasons;

  /// Single QR payments. The totals typed at pack up are in [qrTotals].
  final List<QrPayment> qr;
  final List<StockRow> stock;

  /// Night key → the QR total typed at pack up.
  final Map<String, int> qrTotals;

  /// Night key → how much of its QR money was TNG. Missing = not answered.
  final Map<String, TngAnswer> tng;

  bool get hasSample =>
      places.any((p) => p.sample) ||
      stalls.any((s) => s.sample) ||
      qr.any((q) => q.sample) ||
      stock.any((s) => s.sample);

  Place? place(int? id) {
    for (final p in places) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<Place> get activePlaces => places.where((p) => !p.archived).toList();

  /// Active places as the jadual logic needs them.
  List<JadualPlace> get jadual => [
    for (final p in activePlaces)
      JadualPlace(id: p.id, name: p.name, days: p.days, closesAt: p.closesAt),
  ];

  /// Active places on the jadual for [night].
  List<Place> placesOn(DateTime night) => [
    for (final j in placesOnJadual(jadual, night)) place(j.id)!,
  ];

  RestReason restReason(DateTime night) =>
      RestReason.of(restReasons[nightKey(night)] ?? '');
}

const emptyProfile = Profile(
  id: 1,
  sellerName: '',
  stallName: '',
  product: '',
  stallSetUp: false,
  sample: false,
  salaryThresholdSen: 50000,
);

class PlaceDraft {
  const PlaceDraft({
    this.id,
    required this.name,
    required this.feeSen,
    this.days = 0,
    this.closesAt,
  });
  final int? id;
  final String name;
  final int feeSen;

  /// Jadual weekday bits; see money/jadual.dart.
  final int days;

  /// Closing time in minutes after midnight, or null.
  final int? closesAt;
}

class StallRepo {
  StallRepo(this.db);
  final AppDatabase db;

  Future<StallSnapshot> load() async {
    final profile = await (db.select(
      db.profiles,
    )..where((p) => p.id.equals(1))).getSingleOrNull();
    final places = await (db.select(
      db.places,
    )..orderBy([(p) => OrderingTerm(expression: p.id)])).get();
    final stalls =
        await (db.select(db.stalls)..orderBy([
              (s) => OrderingTerm(expression: s.night),
              (s) => OrderingTerm(expression: s.startedAt),
              (s) => OrderingTerm(expression: s.id),
            ]))
            .get();
    final marks = await db.select(db.stallNights).get();
    final resting = marks.where((n) => n.resting);
    final qr = await (db.select(
      db.qrPayments,
    )..orderBy([(q) => OrderingTerm(expression: q.at)])).get();
    final stock = await (db.select(
      db.stockBuys,
    )..orderBy([(s) => OrderingTerm(expression: s.bought)])).get();
    return StallSnapshot(
      profile: profile ?? emptyProfile,
      places: places,
      stalls: stalls,
      restingNights: {for (final r in resting) r.night},
      restReasons: {
        for (final r in resting)
          if (r.restReason.isNotEmpty) r.night: r.restReason,
      },
      qr: [
        for (final q in qr)
          if (q.source != qrTotalSource) q,
      ],
      qrTotals: {
        for (final q in qr)
          if (q.source == qrTotalSource) q.night: q.sen,
      },
      tng: {
        for (final n in marks)
          if (TngPart.of(n.tngPart) case final part?)
            n.night: TngAnswer(part, n.tngSen),
      },
      stock: stock,
    );
  }

  /// Emits now, then again whenever any stall table changes.
  Stream<StallSnapshot> watch() async* {
    yield await load();
    await for (final _ in db.tableUpdates(
      TableUpdateQuery.onAllTables([
        db.profiles,
        db.places,
        db.stallNights,
        db.stalls,
        db.qrPayments,
        db.stockBuys,
      ]),
    )) {
      yield await load();
    }
  }

  // ---- setup

  Future<void> saveSetup({
    required String stallName,
    required String product,
    required List<PlaceDraft> places,
  }) => db.transaction(() async {
    await db
        .into(db.profiles)
        .insertOnConflictUpdate(
          ProfilesCompanion(
            id: const Value(1),
            stallName: Value(stallName.trim()),
            product: Value(product.trim()),
            stallSetUp: const Value(true),
            sample: const Value(false),
          ),
        );
    final keep = <int>{};
    for (final p in places) {
      if (p.name.trim().isEmpty) continue;
      if (p.id == null) {
        keep.add(
          await db
              .into(db.places)
              .insert(
                PlacesCompanion.insert(
                  name: p.name.trim(),
                  feeSen: Value(p.feeSen),
                  days: Value(p.days),
                  closesAt: Value(p.closesAt),
                ),
              ),
        );
      } else {
        keep.add(p.id!);
        await (db.update(db.places)..where((x) => x.id.equals(p.id!))).write(
          PlacesCompanion(
            name: Value(p.name.trim()),
            feeSen: Value(p.feeSen),
            days: Value(p.days),
            closesAt: Value(p.closesAt),
            archived: const Value(false),
          ),
        );
      }
    }
    // Places taken off the list are archived, never deleted: old nights
    // still show where they were.
    await (db.update(db.places)..where((x) => x.id.isNotIn(keep))).write(
      const PlacesCompanion(archived: Value(true)),
    );
  });

  /// One more place, added from Start without opening the whole setup.
  Future<int> addPlace({required String name, required int feeSen}) => db
      .into(db.places)
      .insert(PlacesCompanion.insert(name: name.trim(), feeSen: Value(feeSen)));

  // ---- tonight

  Future<int> startStall({
    required DateTime night,
    required int? placeId,
    required int floatStartSen,
    required int feeSen,
    String runBy = '',
    required DateTime now,
  }) => db
      .into(db.stalls)
      .insert(
        StallsCompanion.insert(
          night: nightKey(night),
          placeId: Value(placeId),
          runBy: Value(runBy.trim()),
          floatStartSen: floatStartSen,
          feeSen: Value(feeSen),
          startedAt: now,
        ),
      );

  /// The answers at pack up. The other numbers of the stall (sold, fee, cash
  /// taken) stay as they are.
  Future<void> packUp({
    required int stallId,
    required int floatEndSen,
    required int qrTotalSen,
    required int cashForSuppliesSen,
    required bool feeFromBox,
    required int goodsCostSen,
    TngAnswer? tng,
    required DateTime now,
  }) => db.transaction(() async {
    final row = db.select(db.stalls)..where((s) => s.id.equals(stallId));
    final night = (await row.getSingle()).night;
    await (db.update(db.stalls)..where((s) => s.id.equals(stallId))).write(
      StallsCompanion(
        floatEndSen: Value(floatEndSen),
        cashForSuppliesSen: Value(cashForSuppliesSen),
        feeFromBox: Value(feeFromBox),
        goodsCostSen: Value(goodsCostSen),
        packedAt: Value(now),
      ),
    );
    await setQrTotal(night, qrTotalSen);
    if (tng != null) await setTng(night, tng);
  });

  /// Saves every field of a stall, for fixing a night later. Without a
  /// [qrTotalSen] the night's QR total stays as it is.
  Future<void> updateStall(Stall s, {int? qrTotalSen, TngAnswer? tng}) =>
      db.transaction(() async {
        await db.update(db.stalls).replace(s);
        if (qrTotalSen != null) await setQrTotal(s.night, qrTotalSen);
        if (tng != null) await setTng(s.night, tng);
      });

  /// How much of the night's QR money was TNG. A rest-day mark stays.
  Future<void> setTng(String night, TngAnswer a) => db
      .into(db.stallNights)
      .insertOnConflictUpdate(
        StallNightsCompanion.insert(
          night: night,
          tngPart: Value(a.part.name),
          tngSen: Value(a.part == TngPart.part ? a.sen : 0),
        ),
      );

  /// A night with no stall left keeps only its rest-day mark.
  Future<void> _clearLooseTng() =>
      (db.update(db.stallNights)..where(
            (n) => n.night.isNotInQuery(
              db.selectOnly(db.stalls)..addColumns([db.stalls.night]),
            ),
          ))
          .write(
            const StallNightsCompanion(tngPart: Value(''), tngSen: Value(0)),
          );

  /// The one QR total of a night, in place of an earlier one. Nothing is kept
  /// when it says no more than the single payments already do.
  Future<void> setQrTotal(String night, int sen) => db.transaction(() async {
    final rows = await (db.select(
      db.qrPayments,
    )..where((q) => q.night.equals(night) & q.moneyIn)).get();
    var payments = 0;
    for (final q in rows) {
      if (q.source == qrTotalSource) {
        await deleteQr(q.id);
      } else if (isBusiness(q)) {
        payments += q.sen;
      }
    }
    if (sen <= payments) return;
    final d = parseNightKey(night);
    await db
        .into(db.qrPayments)
        .insert(
          QrPaymentsCompanion.insert(
            at: DateTime(d.year, d.month, d.day, 12),
            night: night,
            sen: sen,
            moneyIn: true,
            source: qrTotalSource,
            decision: const Value('business'),
            hasTime: const Value(false),
          ),
        );
  });

  /// The QR total typed for a night goes with the night's last stall.
  Future<void> deleteStall(int id) => db.transaction(() async {
    final row = await (db.select(
      db.stalls,
    )..where((s) => s.id.equals(id))).getSingleOrNull();
    if (row == null) return;
    await (db.delete(db.stalls)..where((s) => s.id.equals(id))).go();
    final left = await (db.select(
      db.stalls,
    )..where((s) => s.night.equals(row.night))).get();
    if (left.isEmpty) {
      await (db.delete(db.qrPayments)..where(
            (q) => q.night.equals(row.night) & q.source.equals(qrTotalSource),
          ))
          .go();
      await _clearLooseTng();
    }
  });

  /// Marking a night "Not selling" keeps its stall records (the HTML deleted
  /// them); unmarking brings them back.
  /// Your own choice, so the night is yours even if the sample marked it.
  /// Unmarking clears the reason.
  Future<void> setResting(
    DateTime night,
    bool resting, {
    RestReason reason = RestReason.none,
  }) => db
      .into(db.stallNights)
      .insertOnConflictUpdate(
        StallNightsCompanion.insert(
          night: nightKey(night),
          resting: Value(resting),
          sample: const Value(false),
          restReason: Value(resting ? reason.key : ''),
        ),
      );

  /// The sample stall's rained-out night. Never touches a night you marked.
  Future<void> addSampleRestNight(DateTime night) => db
      .into(db.stallNights)
      .insert(
        StallNightsCompanion.insert(
          night: nightKey(night),
          resting: const Value(true),
          sample: const Value(true),
          restReason: Value(RestReason.hujan.key),
        ),
        mode: InsertMode.insertOrIgnore,
      );

  // ---- stock

  Future<int> addStock({
    required String name,
    required DateTime bought,
    required int costSen,
    required int nights,
  }) => db
      .into(db.stockBuys)
      .insert(
        StockBuysCompanion.insert(
          name: name.trim(),
          bought: nightKey(bought),
          costSen: costSen,
          nights: nights,
        ),
      );

  Future<void> deleteStock(int id) =>
      (db.delete(db.stockBuys)..where((s) => s.id.equals(id))).go();

  // ---- QR (step 5 fills these from screenshots and statements)

  Future<int> addQr({
    required DateTime at,
    required int sen,
    required bool moneyIn,
    required String source,
    String description = '',
    String guess = 'unsure',
    String guessReason = '',
    String? decision,
    bool sample = false,
    bool hasTime = true,
    int? txId,
  }) => db
      .into(db.qrPayments)
      .insert(
        QrPaymentsCompanion.insert(
          at: at,
          // Without a time, the date itself is the night.
          night: nightKey(hasTime ? nightDateFor(at) : dayOf(at)),
          sen: sen,
          moneyIn: moneyIn,
          source: source,
          description: Value(description),
          guess: Value(guess),
          guessReason: Value(guessReason),
          decision: Value(decision),
          hasTime: Value(hasTime),
          txId: Value(txId),
          sample: Value(sample),
        ),
      );

  Future<void> deleteQr(int id) =>
      (db.delete(db.qrPayments)..where((q) => q.id.equals(id))).go();

  Future<void> decideQr(int id, String? decision) =>
      (db.update(db.qrPayments)..where((q) => q.id.equals(id))).write(
        QrPaymentsCompanion(decision: Value(decision)),
      );

  // ---- sample

  /// Removes everything the sample stall added, and nothing else.
  Future<void> clearSample() => db.transaction(() async {
    await (db.delete(db.qrPayments)..where((q) => q.sample.equals(true))).go();
    await (db.delete(db.stockBuys)..where((s) => s.sample.equals(true))).go();
    await (db.delete(db.stalls)..where((s) => s.sample.equals(true))).go();
    await (db.delete(db.stallNights)..where((n) => n.sample.equals(true))).go();
    await _clearLooseTng();
    // A sample place your own nights used becomes yours; the rest go.
    final used =
        await (db.selectOnly(db.stalls, distinct: true)
              ..addColumns([db.stalls.placeId])
              ..where(db.stalls.placeId.isNotNull()))
            .map((r) => r.read(db.stalls.placeId)!)
            .get();
    await (db.update(db.places)
          ..where((p) => p.sample.equals(true) & p.id.isIn(used)))
        .write(const PlacesCompanion(sample: Value(false)));
    await (db.delete(db.places)..where((p) => p.sample.equals(true))).go();
    // Only the stall part of the profile; money settings stay.
    await (db.update(db.profiles)..where((p) => p.sample.equals(true))).write(
      const ProfilesCompanion(
        stallName: Value(''),
        product: Value(''),
        stallSetUp: Value(false),
        sample: Value(false),
      ),
    );
  });
}

final stallRepoProvider = Provider<StallRepo>(
  (ref) => StallRepo(ref.watch(databaseProvider)),
);

final stallSnapshotProvider = StreamProvider<StallSnapshot>(
  (ref) => ref.watch(stallRepoProvider).watch(),
);

/// The clock, so tests can fix "now".
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
