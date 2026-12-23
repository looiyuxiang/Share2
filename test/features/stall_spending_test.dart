import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/app/strings.dart';
import 'package:share2_money/data/database.dart';
import 'package:share2_money/data/stall_repo.dart';
import 'package:share2_money/features/calendar/month_grid.dart';
import 'package:share2_money/features/stall/stall_book.dart';
import 'package:share2_money/money/dates.dart';

import '../helpers.dart';

/// A stall with one packed up night: RM150.00 cash sales, RM10.00 fee.
Future<void> _oneNight(StallRepo repo) async {
  await repo.db
      .into(repo.db.profiles)
      .insertOnConflictUpdate(
        ProfilesCompanion.insert(
          id: const Value(1),
          stallSetUp: const Value(true),
        ),
      );
  await repo.db
      .into(repo.db.stalls)
      .insert(
        StallsCompanion.insert(
          night: '2026-12-16',
          floatStartSen: 5000,
          floatEndSen: const Value(20000),
          feeSen: const Value(1000),
          startedAt: testNow,
        ),
      );
}

Future<void> _spend(WidgetTester tester, {String note = ''}) async {
  await openAdd(tester, S.addSpending);
  await typeKeys(tester, '40');
  await tapText(tester, S.next);
  if (note.isNotEmpty) {
    await tapText(tester, S.addNote);
    await tester.enterText(find.byType(TextField), note);
    await tapText(tester, S.save);
  }
}

void main() {
  tearDown(() => language = Language.english);

  testWidgets('a spending for the stall comes off the night once', (
    tester,
  ) async {
    final db = await pumpApp(tester, seed: _oneNight);
    Future<StallBook> book() async => StallBook.from(
      (await tester.runAsync(() => StallRepo(db).watch().first))!,
    );

    await _spend(tester, note: 'Ayam');
    await tapText(tester, S.forMyStall);
    expect(
      find.text(S.stallCostSaved('RM40.00', 'Wed 16 Dec')),
      findsOneWidget,
    );
    // 150.00 cash sales − 10.00 fee − 40.00 chicken = 100.00.
    final n = (await book()).night(day(2026, 12, 16))!;
    expect(n.stockSen, 4000);
    expect(n.profit, 10000);
    // It is the stall's cost, so Money doesn't count it again.
    expect(await tester.runAsync(db.select(db.transactions).get), isEmpty);

    // The night shows it with its working, and it can be taken out.
    await letSnackBarGo(tester);
    await letSnackBarGo(tester);
    await tapTab(tester, S.tabCalendar);
    await tester.tap(find.byType(DayCard));
    await settle(tester);
    expect(find.text('${S.stockUsed}: Ayam: RM40.00'), findsOneWidget);
    await scrollTo(tester, find.byIcon(Icons.close));
    await tester.tap(find.byIcon(Icons.close));
    await settle(tester);
    expect(find.text(S.removeCostAsk('Ayam')), findsOneWidget);
    await tapText(tester, S.delete);
    expect((await book()).night(day(2026, 12, 16))!.profit, 14000);
  });

  testWidgets('Undo takes it back; without a note it still has a name', (
    tester,
  ) async {
    final db = await pumpApp(tester, seed: _oneNight);
    await _spend(tester);
    await tapText(tester, S.forMyStall);
    final book = StallBook.from(
      (await tester.runAsync(() => StallRepo(db).watch().first))!,
    );
    expect(
      book.nights.values.single.stock.single.working,
      'Goods for the stall: RM40.00',
    );
    await tapText(tester, S.undo);
    expect(await tester.runAsync(db.select(db.stockBuys).get), isEmpty);
  });

  testWidgets('no stall, or money in: no stall choice', (tester) async {
    await pumpApp(tester);
    await _spend(tester);
    expect(find.text(S.forMyStall), findsNothing);
  });

  testWidgets('money in is never a stall cost', (tester) async {
    await pumpApp(tester, seed: _oneNight);
    await _spend(tester);
    expect(find.text(S.forMyStall), findsOneWidget);
    await tapText(tester, S.isMoneyIn);
    expect(find.text(S.forMyStall), findsNothing);
  });
}
