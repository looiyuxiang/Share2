// Draws the placeholder launcher icon: a gold coin with "S2" on purple.
// PLACEHOLDER until there is a real logo. Run from the project folder:
//   flutter test tool/make_icons.dart
// It writes the Android launcher PNGs (legacy and adaptive foreground).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const purple = Color(0xFF2E1452);
const gold = Color(0xFFD4AF37);
const res = 'android/app/src/main/res';

/// [px] square. [full]: a legacy icon with its own purple tile; otherwise
/// an adaptive foreground (108dp canvas, art inside the 66dp safe circle)
/// on a clear background.
Future<Uint8List> draw(int px, {required bool full}) async {
  final rec = ui.PictureRecorder();
  final c = Canvas(rec);
  final s = px.toDouble();
  final centre = Offset(s / 2, s / 2);
  if (full) {
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, s, s),
        Radius.circular(s * 0.22),
      ),
      Paint()..color = purple,
    );
  }
  // The coin: as wide as 70% of a legacy tile, 56% of the adaptive canvas.
  final r = s * (full ? 0.35 : 0.28);
  c.drawCircle(centre, r, Paint()..color = gold);
  c.drawCircle(
    centre,
    r * 0.84,
    Paint()
      ..color = purple
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.06,
  );
  final tp = TextPainter(
    text: TextSpan(
      text: 'S2',
      style: TextStyle(
        fontFamily: 'DMSerifDisplay',
        fontSize: r * 0.95,
        color: purple,
        height: 1,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(c, centre - Offset(tp.width / 2, tp.height / 2));
  final img = await rec.endRecording().toImage(px, px);
  final data = await img.toByteData(format: ui.ImageByteFormat.png);
  img.dispose();
  return data!.buffer.asUint8List();
}

void main() {
  testWidgets('make launcher icons', (tester) async {
    await tester.runAsync(() async {
      final bytes = File(
        'assets/fonts/DMSerifDisplay-Regular.ttf',
      ).readAsBytesSync();
      await (FontLoader(
        'DMSerifDisplay',
      )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
      const dpi = {
        'mdpi': 1.0,
        'hdpi': 1.5,
        'xhdpi': 2.0,
        'xxhdpi': 3.0,
        'xxxhdpi': 4.0,
      };
      for (final MapEntry(key: name, value: k) in dpi.entries) {
        File(
          '$res/mipmap-$name/ic_launcher.png',
        ).writeAsBytesSync(await draw((48 * k).round(), full: true));
        File(
          '$res/mipmap-$name/ic_launcher_foreground.png',
        ).writeAsBytesSync(await draw((108 * k).round(), full: false));
      }
    });
  });
}
