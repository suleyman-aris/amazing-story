import 'dart:ui';

import 'package:flutter/rendering.dart';

/// Open-book line icon of the splash (spec: SVG viewBox 104×80), drawn
/// progressively: each part shows the first [outline] / [spine] / [lines]
/// share (0–1) of its path length.
class BookPainter extends CustomPainter {
  BookPainter({
    required this.outline,
    required this.spine,
    required this.lines,
  });

  final double outline;
  final double spine;
  final double lines;

  static const amber = Color(0xFFF5B84B);
  static const lilac = Color(0xFFB9A8F5);

  /// Paths are built once and shared by every frame.
  static final Path _outline = Path()
    ..moveTo(52, 18)
    ..cubicTo(40, 8, 22, 6, 6, 10)
    ..lineTo(6, 70)
    ..cubicTo(22, 66, 40, 68, 52, 76)
    ..cubicTo(64, 68, 82, 66, 98, 70)
    ..lineTo(98, 10)
    ..cubicTo(82, 6, 64, 8, 52, 18)
    ..close();

  static final Path _spine = Path()
    ..moveTo(52, 18)
    ..lineTo(52, 76);

  /// Three text lines on each page, following the page curve.
  static final Path _pageLines = () {
    final p = Path();
    for (final y in [24.0, 36.0, 48.0]) {
      p
        ..moveTo(14, y)
        ..cubicTo(24, y - 3, 36, y - 2, 44, y + 4);
      p
        ..moveTo(90, y)
        ..cubicTo(80, y - 3, 68, y - 2, 60, y + 4);
    }
    return p;
  }();

  static final List<PathMetric> _outlineMetrics =
      _outline.computeMetrics().toList();
  static final List<PathMetric> _spineMetrics =
      _spine.computeMetrics().toList();
  static final List<PathMetric> _lineMetrics =
      _pageLines.computeMetrics().toList();

  /// The first [t] share of the whole path (all contours together).
  static Path partial(List<PathMetric> metrics, double t) {
    final out = Path();
    if (t <= 0) return out;
    final total = metrics.fold<double>(0, (s, m) => s + m.length);
    var left = total * t.clamp(0.0, 1.0);
    for (final m in metrics) {
      if (left <= 0) break;
      out.addPath(m.extractPath(0, left < m.length ? left : m.length),
          Offset.zero);
      left -= m.length;
    }
    return out;
  }

  /// Page lines are drawn side by side (all at once), not one after another.
  static Path _partialEach(List<PathMetric> metrics, double t) {
    final out = Path();
    if (t <= 0) return out;
    for (final m in metrics) {
      out.addPath(m.extractPath(0, m.length * t.clamp(0.0, 1.0)), Offset.zero);
    }
    return out;
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 104, size.height / 80);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      partial(_outlineMetrics, outline),
      stroke
        ..color = amber
        ..strokeWidth = 2.5,
    );
    canvas.drawPath(partial(_spineMetrics, spine), stroke);
    canvas.drawPath(
      _partialEach(_lineMetrics, lines),
      stroke
        ..color = lilac
        ..strokeWidth = 1.6,
    );
  }

  @override
  bool shouldRepaint(BookPainter old) =>
      old.outline != outline || old.spine != spine || old.lines != lines;
}
