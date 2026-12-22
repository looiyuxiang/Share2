import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/data/database.dart';
import 'package:share2_money/data/money_repo.dart';
import 'package:share2_money/data/stall_repo.dart';
import 'package:share2_money/data/statement_import.dart';
import 'package:share2_money/features/stall/stall_book.dart';
import 'package:share2_money/money/categories.dart';
import 'package:share2_money/money/dates.dart';
import 'package:share2_money/money/spending.dart';

final now = DateTime(2026, 12, 16, 19);

void main() {
  late AppDatabase db;
  late StallRepo stall;
  late MoneyRepo money;
  late StatementImporter importer;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    stall = StallRepo(db);
    money = MoneyRepo(db);
    importer = StatementImporter(db);
  });
  tearDown(() => db.close());

  Future<void> setUpStall() => stall.saveSetup(
    stallName: 'Matcha Kita',
    product: 'Matcha',
    places: const [PlaceDraft(name: 'Taman Melati', feeSen: 1500)],
  );

  NewTx row(String desc, int sen, Direction dir, {int d = 15}) => NewTx(
    date: day(2026, 12, d),
    description: desc,
    sen: sen,
    dir: dir,
    bank: 'TNG eWallet',
  );

  final statement = [
    row('DUITNOW QR RECEIVE FROM ALI', 800, Direction.moneyIn),
    row('DUITNOW QR RECEIVE FROM ABU', 800, Direction.moneyIn),
    row('PASAR BORONG SUSU SEGAR', 5000, Direction.moneyOut),
    row('GRABFOOD', 2340, Direction.moneyOut),
  ];

  test('no stall set up: Money only', () async {
    expect(await importer.tags(statement), everyElement(QrTag.none));
    final r = await importer.add(statement, source: TxSource.pdf, now: now);
    expect(r.qrNew, 0);
    expect((await stall.load()).qr, isEmpty);
    expect(await money.load(), hasLength(4));
  });

  test('stall QR rows join the stall, guessed and linked', () async {
    await setUpStall();
    expect(await importer.tags(statement), [
      QrTag.newPayment,
      QrTag.newPayment,
      QrTag.newPayment,
      QrTag.none,
    ]);
    final r = await importer.add(statement, source: TxSource.pdf, now: now);
    expect((r.added, r.qrNew, r.qrMatched), (4, 3, 0));

    final qr = (await stall.load()).qr;
    expect(qr.map((q) => (q.sen, q.night, q.guess, q.hasTime)), [
      (800, '2026-12-15', 'business', false),
      (800, '2026-12-15', 'business', false),
      (5000, '2026-12-15', 'business', false),
    ]);
    expect(qr.every((q) => q.txId != null), isTrue);

    // The night counts them: QR in RM16.00, supplies RM50.00 out.
    final book = StallBook.from(await stall.load());
    final n = book.night(day(2026, 12, 15))!;
    expect((n.qrIn, n.qrOut), (1600, 5000));
  });

  test('decision B: stall payments leave Money totals, and come back if '
      'you say personal', () async {
    await setUpStall();
    await importer.add(statement, source: TxSource.pdf, now: now);
    var saved = await money.load();
    expect(saved.where((s) => s.isStall), hasLength(3));
    // Only GrabFood is your own money.
    expect(totals(saved.map((s) => s.tx)).moneyOut, 2340);
    expect(totals(saved.map((s) => s.tx)).moneyIn, 0);

    final ali = (await stall.load()).qr.first;
    await stall.decideQr(ali.id, 'personal');
    saved = await money.load();
    expect(totals(saved.map((s) => s.tx)).moneyIn, 800);
  });

  test('a payment you already have is linked, not added again', () async {
    await setUpStall();
    // From a screenshot: RM8.00 at 9:01 PM, and another at 9:30 PM.
    for (final m in [1, 30]) {
      await stall.addQr(
        at: DateTime(2026, 12, 15, 21, m),
        sen: 800,
        moneyIn: true,
        source: 'screenshot',
        guess: 'business',
      );
    }
    expect(await importer.tags(statement), [
      QrTag.sameAsSaved,
      QrTag.sameAsSaved,
      QrTag.newPayment,
      QrTag.none,
    ]);
    final r = await importer.add(statement, source: TxSource.pdf, now: now);
    expect((r.qrNew, r.qrMatched), (1, 2));
    final qr = (await stall.load()).qr;
    expect(qr, hasLength(3)); // 2 screenshots + the supplier payment
    final n = StallBook.from(await stall.load()).night(day(2026, 12, 15))!;
    expect(n.qrIn, 1600); // not 3200

    // Uploading the same statement again links nothing twice.
    final again = await importer.tags(statement);
    expect(again.where((t) => t == QrTag.sameAsSaved), isEmpty);
  });

  test('removing the statement takes its own QR rows, keeps yours', () async {
    await setUpStall();
    await stall.addQr(
      at: DateTime(2026, 12, 15, 21, 1),
      sen: 800,
      moneyIn: true,
      source: 'hand',
      guess: 'business',
    );
    await importer.add(statement, source: TxSource.pdf, now: now);
    await money.deleteBank('TNG eWallet');
    final qr = (await stall.load()).qr;
    expect(qr.single.source, 'hand');
    expect(qr.single.txId, isNull);
    expect(await money.load(), isEmpty);
  });

  test('the QR total typed at pack up is never paired or added to', () async {
    await setUpStall();
    final id = await stall.startStall(
      night: day(2026, 12, 15),
      placeId: null,
      floatStartSen: 5000,
      feeSen: 0,
      now: DateTime(2026, 12, 15, 18),
    );
    // Two customers paid RM8.00 each.
    await stall.packUp(
      stallId: id,
      floatEndSen: 5000,
      qrTotalSen: 1600,
      cashForSuppliesSen: 0,
      feeFromBox: false,
      goodsCostSen: 0,
      now: DateTime(2026, 12, 15, 23),
    );
    expect(
      await importer.tags([row('DUITNOW QR RECEIVE', 1600, Direction.moneyIn)]),
      [QrTag.newPayment],
    );
    await importer.add(statement, source: TxSource.pdf, now: now);
    final book = StallBook.from(await stall.load());
    expect(book.night(day(2026, 12, 15))!.qrIn, 1600); // not 3200
    expect(book.qrIn(day(2026, 12, 15)).payments, 1600); // 8.00 + 8.00
  });

  test('sample payments never pair with a real statement', () async {
    await setUpStall();
    await stall.addQr(
      at: DateTime(2026, 12, 15, 21, 1),
      sen: 800,
      moneyIn: true,
      source: 'sample',
      guess: 'business',
      sample: true,
    );
    final tags = await importer.tags(statement.take(1).toList());
    expect(tags, [QrTag.newPayment]);
  });
}
