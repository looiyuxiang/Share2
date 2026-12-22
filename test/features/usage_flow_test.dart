import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/app/strings.dart';
import 'package:share2_money/app/usage.dart';
import 'package:share2_money/data/lock_repo.dart';

import '../helpers.dart';

class FakeSender implements UsageSender {
  FakeSender({this.broken = false});
  final bool broken;
  final sent = <String>[];
  bool? collecting;

  @override
  bool get ready => true;
  @override
  Future<void> setCollecting(bool on) async {
    if (broken) throw StateError('no internet');
    collecting = on;
  }

  @override
  Future<void> send(UsageEvent event) async {
    if (broken) throw StateError('no internet');
    sent.add(event.key);
  }
}

void main() {
  testWidgets('no sender yet: nobody is asked, no switch in Me', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text(S.usageAsk), findsNothing);
    await tapTab(tester, S.tabMe);
    await scrollTo(tester, find.text(S.yourData));
    expect(find.text(S.usageSwitch), findsNothing);
  });

  testWidgets('nothing is counted before an answer, or after "Tak nak"', (
    tester,
  ) async {
    final sender = FakeSender();
    final db = await pumpApp(
      tester,
      overrides: [usageSenderProvider.overrideWithValue(sender)],
    );
    expect(find.text(S.usageAsk), findsOneWidget);
    expect(sender.collecting, isFalse);
    expect(sender.sent, isEmpty);

    await tapText(tester, S.usageNo);
    expect(find.text(S.usageAsk), findsNothing);
    await tapTab(tester, S.tabCalendar);
    expect(sender.collecting, isFalse);
    expect(sender.sent, isEmpty);
    final s = await tester.runAsync(LockRepo(db).load);
    expect(usageChoiceOf(s!), UsageChoice.no); // so it never asks again
  });

  testWidgets('"Boleh" counts, and the switch in Me stops it', (tester) async {
    final sender = FakeSender();
    await pumpApp(
      tester,
      overrides: [usageSenderProvider.overrideWithValue(sender)],
    );
    await tapText(tester, S.usageYes);
    expect(sender.collecting, isTrue);
    expect(sender.sent, ['app_open']);

    await tapTab(tester, S.tabCalendar);
    await tapTab(tester, S.tabCalendar); // already there: not again
    expect(sender.sent, ['app_open', 'calendar_opened']);

    await tapTab(tester, S.tabMe);
    await tapText(tester, S.usageSwitch);
    expect(sender.collecting, isFalse);
    await tapTab(tester, S.tabCalendar);
    expect(sender.sent, ['app_open', 'calendar_opened']);
  });

  testWidgets('a night: set up, start and pack up are counted once each', (
    tester,
  ) async {
    final sender = FakeSender();
    await pumpApp(
      tester,
      overrides: [usageSenderProvider.overrideWithValue(sender)],
    );
    await tapText(tester, S.usageYes);
    await tapText(tester, S.setUpStall);
    await tester.enterText(field(S.stallNameLabel), 'Matcha Aina');
    await tapText(tester, S.save);
    await tapText(tester, S.startSelling);
    await tester.enterText(field(S.floatStart), '100');
    await tapText(tester, S.startSelling);
    await letSnackBarGo(tester);
    await tapText(tester, S.packUp);
    await tester.enterText(field(S.floatEnd), '250');
    await tapText(tester, S.packUp);
    expect(sender.sent, [
      'app_open',
      'stall_setup_done',
      'night_started',
      'night_packed_up',
    ]);
  });

  testWidgets('a sender that fails never disturbs the seller', (tester) async {
    await pumpApp(
      tester,
      overrides: [
        usageSenderProvider.overrideWithValue(FakeSender(broken: true)),
      ],
    );
    await tapText(tester, S.usageYes);
    await tapTab(tester, S.tabCalendar);
    expect(find.text(S.usageAsk), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the question fits at 200% text and passes tap rules', (
    tester,
  ) async {
    await pumpApp(
      tester,
      textScale: 2,
      narrow: true,
      overrides: [usageSenderProvider.overrideWithValue(FakeSender())],
    );
    expect(tester.takeException(), isNull);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await tapText(tester, S.usageNo);
    expect(find.text(S.usageAsk), findsNothing);
  });

  test('events are plain names that carry no values', () {
    for (final e in UsageEvent.values) {
      expect(e.key, matches(RegExp(r'^[a-z_]{1,40}$')));
    }
    expect(
      UsageEvent.values.map((e) => e.key).toSet(),
      hasLength(UsageEvent.values.length),
    );
  });
}
