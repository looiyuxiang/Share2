import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/app/strings.dart';
import 'package:share2_money/data/qr_picture_repo.dart';
import 'package:share2_money/features/stall/my_qr_screen.dart';
import 'package:share2_money/features/stall/sample_stall.dart';

import '../helpers.dart';

/// A 1×1 PNG.
final tinyPng = base64.decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA'
  '60e6kgAAAABJRU5ErkJggg==',
);

/// A [w]×[h] PNG of one colour.
Future<Uint8List> pngOf(int w, int h) async {
  final rec = ui.PictureRecorder();
  Canvas(rec).drawRect(
    Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
    Paint()..color = const Color(0xFF2E1452),
  );
  final img = await rec.endRecording().toImage(w, h);
  final data = await img.toByteData(format: ui.ImageByteFormat.png);
  img.dispose();
  return data!.buffer.asUint8List();
}

Future<(int, int)> sizeOf(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(bytes);
  final frame = await codec.getNextFrame();
  final size = (frame.image.width, frame.image.height);
  frame.image.dispose();
  codec.dispose();
  return size;
}

/// The button inside the opened "Delete all records" tile.
Future<void> tapDeleteButton(WidgetTester tester) async {
  final button = find.ancestor(
    of: find.text(S.deleteAll),
    matching: find.byWidgetPredicate((w) => w is OutlinedButton),
  );
  await scrollTo(tester, button);
  await tester.tap(button);
  await settle(tester);
}

void main() {
  group('shrinkPicture', () {
    testWidgets('a small picture is kept as it is', (tester) async {
      await tester.runAsync(() async {
        final png = await pngOf(600, 600);
        expect(identical(await shrinkPicture(png), png), isTrue);
      });
    });

    testWidgets('a big picture is shrunk to 800 on its long side', (
      tester,
    ) async {
      await tester.runAsync(() async {
        expect(await sizeOf(await shrinkPicture(await pngOf(2000, 1000))), (
          800,
          400,
        ));
        expect(await sizeOf(await shrinkPicture(await pngOf(900, 1800))), (
          400,
          800,
        ));
      });
    });

    testWidgets('a file that is not a picture is refused', (tester) async {
      await tester.runAsync(() async {
        await expectLater(
          shrinkPicture(Uint8List.fromList(utf8.encode('Date,Amount\n'))),
          throwsA(isA<NotAPicture>()),
        );
      });
    });
  });

  testWidgets('show my QR: add it, a wrong file, remove it', (tester) async {
    Future<Uint8List?> Function() pick = () async => tinyPng;
    final db = await pumpApp(
      tester,
      seed: (repo) => loadSampleStall(repo, testNow),
      overrides: [qrPicturePickerProvider.overrideWithValue(() => pick())],
    );

    await tapText(tester, S.myQr);
    expect(find.text(S.noQrYet), findsOneWidget);
    await tapText(tester, S.addQrPicture);
    expect(find.text(S.qrSaved), findsOneWidget);
    expect(find.text(S.scanToPay), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) => w is Image && w.semanticLabel == S.myQrTitle,
      ),
      findsOneWidget,
    );
    expect(await tester.runAsync(() => QrPictureRepo(db).load()), tinyPng);

    // Cancelling the picker changes nothing.
    pick = () async => null;
    await tapText(tester, S.changeQrPicture);
    expect(find.text(S.scanToPay), findsOneWidget);

    pick = () async => throw const NotAPicture();
    await tapText(tester, S.changeQrPicture);
    expect(find.text(S.notAPicture), findsOneWidget);
    expect(await tester.runAsync(() => QrPictureRepo(db).load()), tinyPng);

    await tapText(tester, S.removeQrPicture);
    await tapText(tester, S.cancel);
    expect(find.text(S.scanToPay), findsOneWidget);
    await tapText(tester, S.removeQrPicture);
    await tester.tap(find.text(S.removeQrPicture).last);
    await settle(tester);
    expect(find.text(S.qrRemoved), findsOneWidget);
    expect(find.text(S.noQrYet), findsOneWidget);

    // The same picture from Me.
    pick = () async => tinyPng;
    await tapText(tester, S.addQrPicture);
    await pressBack(tester);
    await tapTab(tester, S.tabMe);
    await tapText(tester, S.myQrTitle);
    expect(find.text(S.scanToPay), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('theme: dark from Me', (tester) async {
    await pumpApp(tester);
    MaterialApp app() => tester.widget(find.byType(MaterialApp));
    expect(app().themeMode, ThemeMode.system);

    await tapTab(tester, S.tabMe);
    await scrollTo(tester, find.text(S.themeSystem));
    expect(find.text(S.themeSystem), findsOneWidget);
    await tapText(tester, S.themeTitle);
    await tapText(tester, S.themeDark);
    expect(app().themeMode, ThemeMode.dark);
    expect(find.text(S.themeDark), findsOneWidget);

    await tapText(tester, S.themeTitle);
    await tapText(tester, S.themeLight);
    expect(app().themeMode, ThemeMode.light);
  });

  testWidgets('your data: delete all records asks first', (tester) async {
    await pumpApp(tester, seed: (repo) => loadSampleStall(repo, testNow));
    await tapTab(tester, S.tabMe);
    await tapText(tester, S.yourData);
    expect(find.text(S.dataFacts.first), findsOneWidget);
    // No link until the policy is online.
    expect(find.text(S.privacyPolicy), findsNothing);

    await tapText(tester, S.deleteAll);
    expect(find.text(S.deleteAllWhy), findsOneWidget);
    await tapDeleteButton(tester);
    expect(find.text(S.deleteAllAsk), findsOneWidget);
    await tapText(tester, S.cancel);
    await tapTab(tester, S.tabStall);
    expect(find.text(S.stallEmpty), findsNothing);

    await tapTab(tester, S.tabMe);
    await tapDeleteButton(tester);
    await tapText(tester, S.deleteEverything);
    expect(find.text(S.allDeleted), findsOneWidget);
    await tapTab(tester, S.tabStall);
    expect(find.text(S.stallEmpty), findsOneWidget);
  });

  testWidgets('my QR, theme and your data at 200%', (tester) async {
    await pumpApp(
      tester,
      textScale: 2,
      narrow: true,
      seed: (repo) => loadSampleStall(repo, testNow),
      overrides: [
        qrPicturePickerProvider.overrideWithValue(() async => tinyPng),
      ],
    );
    await scrollTo(tester, find.text(S.myQr));
    await tapText(tester, S.myQr);
    expect(find.text(S.addQrPicture), findsOneWidget);
    await tapText(tester, S.addQrPicture);
    await scrollTo(tester, find.text(S.removeQrPicture));
    await pressBack(tester);

    await tapTab(tester, S.tabMe);
    await scrollTo(tester, find.text(S.themeTitle));
    await tapText(tester, S.themeTitle);
    await tapText(tester, S.themeDark);
    await scrollTo(tester, find.text(S.yourData));
    await tapText(tester, S.yourData);
    await tapText(tester, S.deleteAll);
    await scrollTo(tester, find.text(S.deleteAll).last);
    expect(tester.takeException(), isNull);
  });
}
