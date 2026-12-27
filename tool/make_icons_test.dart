// Generates the app icons from the splash book logo.
// Run:  flutter test tool/make_icons_test.dart
// (kept out of test/ so the normal test run does not rewrite the icons)
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hikaye_ingilizce/features/splash/book_painter.dart';

const _bg = Color(0xFF0F1220);

/// Book + halo on the splash background. [bookShare] is the book width
/// as a share of the canvas; [rounded] gives a rounded-square plate.
class _Icon extends StatelessWidget {
  const _Icon({required this.bookShare, this.rounded = false, this.background = true});

  final double bookShare;
  final bool rounded;
  final bool background;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final s = box.maxWidth;
        final w = s * bookShare;
        return Container(
          width: s,
          height: s,
          decoration: BoxDecoration(
            color: background ? _bg : null,
            borderRadius: rounded ? BorderRadius.circular(s * 0.22) : null,
          ),
          alignment: Alignment.center,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: w * 1.7,
                height: w * 1.7,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [Color(0x4DF5B84B), Color(0x00F5B84B)],
                  ),
                ),
              ),
              CustomPaint(
                size: Size(w, w * 80 / 104),
                painter: BookPainter(outline: 1, spine: 1, lines: 1),
              ),
            ],
          ),
        );
      });
}

Future<void> _render(WidgetTester t, Widget icon, int px, String path) async {
  final key = GlobalKey();
  await t.binding.setSurfaceSize(Size(px.toDouble(), px.toDouble()));
  await t.pumpWidget(Directionality(
    textDirection: TextDirection.ltr,
    child: Center(
      child: RepaintBoundary(
        key: key,
        child: SizedBox(width: px.toDouble(), height: px.toDouble(), child: icon),
      ),
    ),
  ));
  await t.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path)
      ..createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
  });
}

void main() {
  testWidgets('make icons', (t) async {
    const res = 'android/app/src/main/res';
    const densities = {'mdpi': 1.0, 'hdpi': 1.5, 'xhdpi': 2.0, 'xxhdpi': 3.0, 'xxxhdpi': 4.0};
    for (final d in densities.entries) {
      // Legacy icon (Android 7 and older): 48 dp rounded square.
      await _render(t, const _Icon(bookShare: 0.62, rounded: true),
          (48 * d.value).round(), '$res/mipmap-${d.key}/ic_launcher.png');
      // Adaptive foreground (Android 8+): 108 dp, logo inside the 66 dp
      // safe zone; the background colour comes from XML.
      await _render(t, const _Icon(bookShare: 0.42, background: false),
          (108 * d.value).round(), '$res/mipmap-${d.key}/ic_launcher_foreground.png');
    }
    // Web / PWA.
    await _render(t, const _Icon(bookShare: 0.6), 192, 'web/icons/Icon-192.png');
    await _render(t, const _Icon(bookShare: 0.6), 512, 'web/icons/Icon-512.png');
    await _render(t, const _Icon(bookShare: 0.45), 192, 'web/icons/Icon-maskable-192.png');
    await _render(t, const _Icon(bookShare: 0.45), 512, 'web/icons/Icon-maskable-512.png');
    await _render(t, const _Icon(bookShare: 0.7, rounded: true), 32, 'web/favicon.png');
  });
}
