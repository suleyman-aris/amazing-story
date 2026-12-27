import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hikaye_ingilizce/features/splash/book_painter.dart';
import 'package:hikaye_ingilizce/features/splash/splash_screen.dart';
import 'package:hikaye_ingilizce/features/splash/starfield.dart';

const _next = Scaffold(body: Text('NEXT'));

Widget _app(Future<Widget> Function() prepare, {bool still = false}) =>
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(size: const Size(390, 844), disableAnimations: still),
        child: SplashScreen(prepare: prepare),
      ),
    );

/// Advances time frame by frame (one big pump runs only one frame).
Future<void> advance(WidgetTester t, int ms) async {
  for (var i = 0; i < ms ~/ 50; i++) {
    await t.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  testWidgets('plays ~3.2 s, then fades to the next screen', (t) async {
    await t.pumpWidget(_app(() async => _next));
    expect(find.text('Amazing Story'.substring(0, 1)), findsWidgets);
    await advance(t, 2900);
    expect(find.text('NEXT'), findsNothing, reason: 'still animating');
    await advance(t, 1200); // exit (3.0–3.4 s) + 400 ms fade
    expect(find.text('NEXT'), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);
  });

  testWidgets('waits on the last frame until preparing is done', (t) async {
    final ready = Completer<Widget>();
    await t.pumpWidget(_app(() => ready.future));
    await advance(t, 5000);
    expect(find.text('NEXT'), findsNothing);
    ready.complete(_next);
    await advance(t, 1200); // exit + fade
    expect(find.text('NEXT'), findsOneWidget);
  });

  testWidgets('a tap skips the animation', (t) async {
    await t.pumpWidget(_app(() async => _next));
    await t.pump(const Duration(milliseconds: 500));
    await t.tap(find.byType(SplashScreen));
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('NEXT'), findsOneWidget);
  });

  testWidgets('reduced motion: still frame, moves on after 600 ms', (t) async {
    await t.pumpWidget(_app(() async => _next, still: true));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('NEXT'), findsNothing);
    await t.pump(const Duration(milliseconds: 200));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('NEXT'), findsOneWidget);
  });

  testWidgets('a failing prepare shows a message instead of hanging',
      (t) async {
    await t.pumpWidget(_app(() async => throw Exception('db')));
    await advance(t, 4200);
    expect(find.textContaining('Uygulama açılamadı'), findsOneWidget);
  });

  test('book path drawing grows with progress', () {
    final metrics = (Path()
          ..moveTo(0, 0)
          ..lineTo(100, 0))
        .computeMetrics()
        .toList();
    double len(double t) => BookPainter.partial(metrics, t)
        .computeMetrics()
        .fold(0.0, (s, m) => s + m.length);
    expect(len(0), 0);
    expect(len(0.5), closeTo(50, 0.01));
    expect(len(1), closeTo(100, 0.01));
  });

  test('stars twinkle between 0.25 and 1', () {
    for (var s = 0.0; s < 6.4; s += 0.1) {
      final o = StarfieldPainter.starOpacity(s, 0.3);
      expect(o, inInclusiveRange(0.25, 1.0));
    }
  });
}
