// Draws the app icon (gold cross over an open book, colours from the logo) and writes the PNGs
// that flutter_launcher_icons and flutter_native_splash read.
// Run: flutter test tool/make_icons_test.dart   then   dart run flutter_launcher_icons && dart run flutter_native_splash:create
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:khristoni_lama/theme.dart';
import 'package:material_ui/material_ui.dart';

const size = 1024.0;

/// Cross and book on a 1024 square; [scale] shrinks them toward the centre (adaptive icons need a safe margin).
void drawMark(Canvas canvas, {double scale = 1}) {
  canvas.save();
  canvas.translate(size / 2, size / 2);
  canvas.scale(scale);
  canvas.translate(-size / 2, -size / 2);

  final goldPaint = Paint()
    ..shader = ui.Gradient.linear(const Offset(0, 180), const Offset(0, 800), [const Color(0xFFF0CB72), const Color(0xFFB07A22)]);

  // Soft rays behind the cross.
  final rays = Paint()
    ..color = const Color(0x55F0CB72)
    ..strokeWidth = 10
    ..strokeCap = StrokeCap.round;
  for (final end in const [Offset(200, 330), Offset(250, 210), Offset(824, 330), Offset(774, 210), Offset(170, 470), Offset(854, 470)]) {
    canvas.drawLine(const Offset(512, 400), end, rays);
  }

  // Cross.
  canvas.drawRRect(RRect.fromLTRBR(466, 170, 558, 740, const Radius.circular(10)), goldPaint);
  canvas.drawRRect(RRect.fromLTRBR(336, 320, 688, 410, const Radius.circular(10)), goldPaint);

  // Open book: two pages curving up from the spine, like the logo.
  Path page(double dir) => Path()
    ..moveTo(512, 760)
    ..quadraticBezierTo(512 + dir * 150, 640, 512 + dir * 330, 690)
    ..lineTo(512 + dir * 340, 760)
    ..quadraticBezierTo(512 + dir * 160, 720, 512, 830)
    ..close();
  for (final dir in const [-1.0, 1.0]) {
    canvas.drawPath(page(dir), Paint()..color = cream);
    canvas.drawPath(
      page(dir),
      Paint()
        ..shader = goldPaint.shader
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeJoin = StrokeJoin.round,
    );
  }
  canvas.restore();
}

Future<void> writePng(String path, void Function(Canvas) draw) async {
  final recorder = ui.PictureRecorder();
  draw(Canvas(recorder));
  final image = await recorder.endRecording().toImage(size.toInt(), size.toInt());
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  testWidgets('render icon files', (tester) async {
    await tester.runAsync(() async {
      // Full icon (iOS, legacy Android): green tile, no transparency (App Store rejects alpha).
      await writePng('assets/icon/icon.png', (c) {
        c.drawRect(const Rect.fromLTWH(0, 0, size, size), Paint()..color = forest);
        drawMark(c, scale: 0.9);
      });
      // Android adaptive foreground: mark only, inside the 66% safe zone.
      await writePng('assets/icon/foreground.png', (c) => drawMark(c, scale: 0.6));
      // Splash: mark only, on the app's cream (light) or dark background.
      await writePng('assets/icon/splash.png', (c) => drawMark(c, scale: 0.8));
    });
  });
}
