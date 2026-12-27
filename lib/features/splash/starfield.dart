import 'dart:math';

import 'package:flutter/rendering.dart';

/// Twinkling stars (whole screen) and rising amber sparks (under the book),
/// driven by one looping clock: [seconds] since the splash started.
class StarfieldPainter extends CustomPainter {
  StarfieldPainter({
    required this.seconds,
    required this.sparkOrigin,
    required this.sparksVisible,
    this.still = false,
  });

  /// Time in seconds; every effect is a pure function of it.
  final double seconds;

  /// Bottom-centre of the book, where sparks start.
  final Offset sparkOrigin;

  /// Sparks start at 1.4 s (spec).
  final bool sparksVisible;

  /// Reduced motion: stars at full brightness, no sparks.
  final bool still;

  static const starColor = Color(0xFFF2F3FA);
  static const sparkColor = Color(0xFFF5B84B);

  static const starCount = 16;
  static const sparkCount = 7;
  static const starPeriod = 3.2;
  static const sparkPeriod = 2.6;
  static const sparkRise = 120.0;

  /// Fixed seed: the same sky on every launch.
  static final List<({double x, double y, double delay})> _stars = () {
    final r = Random(7);
    return [
      for (var i = 0; i < starCount; i++)
        (x: r.nextDouble(), y: r.nextDouble(), delay: r.nextDouble()),
    ];
  }();

  static final List<({double dx, double delay})> _sparks = () {
    final r = Random(11);
    return [
      for (var i = 0; i < sparkCount; i++)
        (dx: (r.nextDouble() - 0.5) * 70, delay: i / sparkCount),
    ];
  }();

  /// Star opacity 0.25 ↔ 1, smooth (cosine) loop.
  static double starOpacity(double seconds, double delay) {
    final phase = (seconds / starPeriod + delay) % 1.0;
    return 0.25 + 0.75 * (0.5 - 0.5 * cos(phase * 2 * pi));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final star = Paint();
    for (final s in _stars) {
      star.color = starColor.withValues(
          alpha: still ? 1.0 : starOpacity(seconds, s.delay));
      canvas.drawCircle(Offset(s.x * size.width, s.y * size.height), 1, star);
    }
    if (still || !sparksVisible) return;

    final glow = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    final dot = Paint();
    for (final s in _sparks) {
      final t = (seconds / sparkPeriod + s.delay) % 1.0;
      // Fade in quickly, fade out while rising.
      final alpha = t < 0.15 ? t / 0.15 : 1 - (t - 0.15) / 0.85;
      final p = sparkOrigin + Offset(s.dx + sin(t * pi * 2 + s.dx) * 4, -sparkRise * t);
      canvas.drawCircle(
          p, 4, glow..color = sparkColor.withValues(alpha: 0.45 * alpha));
      canvas.drawCircle(p, 2, dot..color = sparkColor.withValues(alpha: alpha));
    }
  }

  @override
  bool shouldRepaint(StarfieldPainter old) =>
      old.seconds != seconds ||
      old.sparkOrigin != sparkOrigin ||
      old.sparksVisible != sparksVisible ||
      old.still != still;
}
