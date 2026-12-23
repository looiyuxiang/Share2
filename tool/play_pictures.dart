// Makes every picture the Google Play page needs, from the real screens and a
// made-up stall. Run it again whenever a screen changes. From the project
// folder:
//   flutter test tool/play_pictures.dart --dart-define=CHINESE_FONTS=<folder>
// The folder holds NotoSansSC-Regular.otf and NotoSansSC-Bold.otf. Without it
// the Chinese pictures are skipped. Writes to docs/play/pictures/.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/app/strings.dart';
import 'package:share2_money/data/database.dart';
import 'package:share2_money/data/lock_repo.dart';
import 'package:share2_money/data/stall_repo.dart';
import 'package:share2_money/features/split/bill_draft.dart';

import '../test/features/broken_words_test.dart' show loadRealFonts;
import '../test/features/language_flow_test.dart' show seedAll;
import '../test/helpers.dart';

const _out = 'docs/play/pictures';
const _chinese = String.fromEnvironment('CHINESE_FONTS');
const _purple = Color(0xFF2E1452);
const _gold = Color(0xFFD4AF37);
const _cream = Color(0xFFF6F0E2);

/// The line above each screenshot. Facts only: no promises, no "best".
const _captions = {
  Language.english: [
    'Start your stall\nwith one tap',
    'Four short questions\nwhen you pack up',
    'Profit or loss,\nwith the working',
    'Every night\non one calendar',
    'Split a bill:\ntap who had what',
    'See how each share\nis worked out',
  ],
  Language.malay: [
    'Mula berniaga\ndengan satu tekan',
    'Empat soalan pendek\nsemasa tutup gerai',
    'Untung atau rugi,\ndengan kiraannya',
    'Setiap malam\ndalam satu kalendar',
    'Bahagi bil: tekan\nsiapa makan apa',
    'Lihat cara setiap\nbahagian dikira',
  ],
  Language.chinese: [
    '点一下就开摊',
    '收摊时回答\n四个简短问题',
    '赚还是亏，\n附上完整算法',
    '每一晚\n都在日历上',
    '分账：点谁吃了什么',
    '每一份怎么算，\n看得清清楚楚',
  ],
};

const _banner = {
  Language.english: 'Stall records for\nnight market sellers',
  Language.malay: 'Rekod gerai untuk\npeniaga pasar malam',
  Language.chinese: '夜市摊主的记账本',
};

Future<void> _save(String path, ui.Picture picture, int w, int h) async {
  final img = await picture.toImage(w, h);
  final data = await img.toByteData(format: ui.ImageByteFormat.png);
  img.dispose();
  File('$_out/$path')
    ..createSync(recursive: true)
    ..writeAsBytesSync(data!.buffer.asUint8List());
}

TextPainter _words(
  String text,
  double size,
  Color colour, {
  TextAlign align = TextAlign.start,
  double maxWidth = double.infinity,
  bool heavy = false,
}) => TextPainter(
  text: TextSpan(
    text: text,
    style: TextStyle(
      fontFamily: 'DMSerifDisplay',
      fontFamilyFallback: const ['ChineseForPictures'],
      fontWeight: heavy ? FontWeight.w700 : null,
      fontSize: size,
      height: 1.15,
      color: colour,
    ),
  ),
  textAlign: align,
  textDirection: TextDirection.ltr,
)..layout(maxWidth: maxWidth);

/// The gold coin of the app icon.
void _coin(Canvas c, Offset centre, double r) {
  c.drawCircle(centre, r, Paint()..color = _gold);
  c.drawCircle(
    centre,
    r * 0.84,
    Paint()
      ..color = _purple
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.06,
  );
  final s2 = TextPainter(
    text: TextSpan(
      text: 'S2',
      style: TextStyle(
        fontFamily: 'DMSerifDisplay',
        fontSize: r * 0.95,
        height: 1,
        color: _purple,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  s2.paint(c, centre - Offset(s2.width / 2, s2.height / 2));
}

/// A market stall's striped awning across the top, [depth] deep.
void _awning(Canvas c, double width, double depth, int stripes) {
  final w = width / stripes;
  for (var i = 0; i < stripes; i++) {
    c.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(i * w, 0, w, depth),
        bottomLeft: Radius.circular(w / 2),
        bottomRight: Radius.circular(w / 2),
      ),
      Paint()..color = i.isEven ? _gold : _cream,
    );
  }
}

/// 1080 × 1920: the caption, then the whole screen under it.
Future<void> _shot(WidgetTester tester, int n) async {
  await tester.pumpAndSettle();
  final view = tester.binding.renderViews.first;
  final size = tester.view.physicalSize;
  await tester.runAsync(() async {
    // ignore: invalid_use_of_protected_member
    final layer = view.layer! as OffsetLayer;
    final screen = await layer.toImage(Offset.zero & size);
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    c.drawColor(_purple, BlendMode.src);
    _awning(c, 1080, 56, 12);
    final words = _words(
      _captions[language]![n - 1],
      76,
      _cream,
      align: TextAlign.center,
      maxWidth: 1000,
      heavy: language == Language.chinese,
    );
    words.paint(c, Offset((1080 - words.width) / 2, 215 - words.height / 2));
    const top = 360.0, bottom = 1880.0;
    final w = (bottom - top) * size.width / size.height;
    final box = Rect.fromLTWH((1080 - w) / 2, top, w, bottom - top);
    final round = RRect.fromRectAndRadius(box, const Radius.circular(44));
    c.drawRRect(round.inflate(8), Paint()..color = _gold);
    c.save();
    c.clipRRect(round);
    c.drawImageRect(
      screen,
      Offset.zero & size,
      box,
      Paint()..filterQuality = FilterQuality.high,
    );
    c.restore();
    await _save('${language.code}/$n.png', rec.endRecording(), 1080, 1920);
    screen.dispose();
  });
}

/// The sample stall as if it were the seller's own: no "sample" notes, and
/// nothing left to check.
Future<void> _seed(StallRepo repo, Language l) async {
  language = l;
  await seedAll(repo);
  await LockRepo(repo.db).setLanguage(l);
  final db = repo.db;
  for (final table in [
    'profiles',
    'places',
    'stall_nights',
    'stalls',
    'qr_payments',
    'stock_buys',
    'transactions',
  ]) {
    await db.customStatement('UPDATE $table SET sample = 0');
  }
  await db
      .update(db.qrPayments)
      .write(const QrPaymentsCompanion(decision: Value('business')));
  // Not every night is a good one: a rest day and a loss.
  await repo.setResting(DateTime.utc(2026, 12, 3), true);
  await db.customStatement(
    "UPDATE stalls SET float_end_sen = 6500 WHERE night = '2026-12-10'",
  );
  await db.customStatement(
    "DELETE FROM qr_payments WHERE night IN ('2026-12-03', '2026-12-10')",
  );
  await LockRepo(db).markBackup(testNow);
}

void main() {
  setUpAll(() async {
    await loadRealFonts();
    final icons = File(
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/'
      'material_fonts/MaterialIcons-Regular.otf',
    ).readAsBytesSync();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(Future.value(ByteData.sublistView(icons)))).load();
    if (_chinese.isNotEmpty) {
      final loader = FontLoader('ChineseForPictures');
      for (final w in ['Regular', 'Bold']) {
        final b = File('$_chinese/NotoSansSC-$w.otf').readAsBytesSync();
        loader.addFont(Future.value(ByteData.sublistView(b)));
      }
      await loader.load();
    }
  });
  tearDown(() => language = Language.english);

  final languages = [
    for (final l in Language.values)
      if (l != Language.chinese || _chinese.isNotEmpty) l,
  ];

  testWidgets('icon and banners', (tester) async {
    await tester.runAsync(() async {
      // Play rounds the corners itself, so this one is a full square.
      final rec = ui.PictureRecorder();
      final c = Canvas(rec)..drawColor(_purple, BlendMode.src);
      _coin(c, const Offset(256, 256), 512 * 0.35);
      await _save('icon-512.png', rec.endRecording(), 512, 512);

      for (final l in languages) {
        language = l;
        final rec = ui.PictureRecorder();
        final c = Canvas(rec)..drawColor(_purple, BlendMode.src);
        _awning(c, 1024, 84, 16);
        final name = _words('Share2 Money', 88, _gold);
        final line = _words(
          _banner[l]!,
          46,
          _cream,
          heavy: l == Language.chinese,
        );
        final top = 84 + (416 - name.height - 16 - line.height) / 2;
        name.paint(c, Offset(72, top));
        line.paint(c, Offset(72, top + name.height + 16));
        _coin(c, const Offset(828, 292), 124);
        await _save('${l.code}/banner.png', rec.endRecording(), 1024, 500);
      }
    });
  });

  for (final l in languages) {
    testWidgets('${l.name}: screenshots', (tester) async {
      debugDisableShadows = false;
      await pumpApp(tester, seed: (repo) => _seed(repo, l));
      // 393 × 760, with room for the clock and battery at the top.
      tester.view.physicalSize = const Size(1081, 2090);
      tester.view.padding = const FakeViewPadding(top: 66);
      await settle(tester);

      await _shot(tester, 1);
      await tapText(tester, S.startSelling);
      await letSnackBarGo(tester);
      await tapText(tester, S.packUp);
      await typeKeys(tester, '286.50');
      await _shot(tester, 2);
      await tapText(tester, S.next);
      await typeKeys(tester, '164');
      await tapText(tester, S.next);
      await typeKeys(tester, '6.20');
      await tapText(tester, S.next);
      await typeKeys(tester, '48');
      await tapText(tester, S.seeResult);
      await _shot(tester, 3);
      await tapText(tester, S.done);
      await tapTab(tester, S.tabCalendar);
      await _shot(tester, 4);

      await tapTab(tester, S.tabAdd);
      await tapText(tester, S.addSplitBill);
      await tapText(tester, S.trySampleReceipt);
      await addFriend(tester, 'Ali');
      await addFriend(tester, 'Siti');
      // Rows of sampleItems: nasi lemak 3, iced tea 2, roti 2, teh 2, maggi 1.
      for (final (who, rows) in [
        (S.everyone, [2]),
        (S.me, [0, 3]),
        ('Siti', [0, 1, 4]),
        ('Ali', [0, 1, 3]),
      ]) {
        await pickPerson(tester, who);
        for (final row in rows) {
          await tapText(tester, sampleItems[row].$1);
        }
      }
      await scrollToTop(tester);
      await _shot(tester, 5);
      await tapText(tester, S.seeShares);
      await scrollToTop(tester);
      await _shot(tester, 6);
      debugDisableShadows = true;
    });
  }
}
