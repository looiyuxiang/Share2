import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/app/strings.dart';
import 'package:share2_money/data/lock_repo.dart';

import '../helpers.dart';
import 'language_flow_test.dart' show seedAll, tour;

/// Tests draw text in a font of square letters unless the real ones are
/// loaded, and only the real ones show whether a word fits.
Future<void> loadRealFonts() async {
  const files = {
    'DMSerifDisplay': ['DMSerifDisplay-Regular'],
    'PlusJakartaSans': [
      'PlusJakartaSans-SemiBold',
      'PlusJakartaSans-ExtraBold',
    ],
    'Inter': ['Inter-Regular', 'Inter-Medium', 'Inter-SemiBold', 'Inter-Bold'],
  };
  for (final MapEntry(:key, :value) in files.entries) {
    final loader = FontLoader(key);
    for (final f in value) {
      final bytes = File('assets/fonts/$f.ttf').readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }
}

/// Texts with a word too long for its box, so it is cut in two: "Betulka-n".
/// Nothing overflows then, so no other test sees it.
Set<String> brokenWords(WidgetTester tester) => {
  for (final e in find.byType(RichText).hitTestable().evaluate())
    if (e.renderObject case final RenderParagraph p
        when p.softWrap &&
            p.getMinIntrinsicWidth(double.infinity) > p.size.width + 0.5)
      p.text.toPlainText(),
};

void main() {
  setUpAll(loadRealFonts);
  tearDown(() => language = Language.english);

  for (final l in [Language.english, Language.malay]) {
    for (final scale in [1.15, 1.3, 2.0]) {
      testWidgets('${l.name} at ${(scale * 100).round()}%: no word is cut', (
        tester,
      ) async {
        await pumpApp(
          tester,
          textScale: scale,
          narrow: true,
          seed: (repo) async {
            await seedAll(repo);
            await LockRepo(repo.db).setLanguage(l);
          },
        );
        final cut = <String>{};
        void look(String where) =>
            cut.addAll(brokenWords(tester).map((w) => '$where: $w'));

        // Start and pack up to the result, then the main screens.
        await tapText(tester, S.startSelling);
        look('Selling');
        await tapText(tester, S.packUp);
        look('Cash');
        await typeKeys(tester, '186.50');
        await tapText(tester, S.next);
        look('QR');
        await tapText(tester, S.noQrTonight);
        look('Paid');
        await tapText(tester, S.nothingPaid);
        look('Goods');
        await tapText(tester, S.noGoods);
        look('Result');
        await tapText(tester, S.done);
        await tour(tester, (where) async => look(where));
        expect(cut, isEmpty);
      });
    }
  }
}
