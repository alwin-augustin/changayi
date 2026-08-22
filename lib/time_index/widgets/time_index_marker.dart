import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../time_index_mode.dart';

/// The mark language of the Time Index: Notes leave a filled ink dot,
/// Kallukal keeps a small stone. Both are drawn by hand — a wobbled closed
/// loop, never a perfect vector shape.
class TimeIndexMarker extends StatelessWidget {
  final TimeIndexMode mode;
  final double size;
  final Color color;
  final int? seed;

  const TimeIndexMarker({
    super.key,
    required this.mode,
    required this.color,
    this.size = 8.0,
    this.seed,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: switch (mode) {
        TimeIndexMode.notes => _NoteDotPainter(color: color),
        TimeIndexMode.stones => _StoneMarkPainter(
            color: color,
            seed: seed ?? 7,
          ),
      },
    );
  }
}

class _NoteDotPainter extends CustomPainter {
  final Color color;
  const _NoteDotPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    // Ink soaks in — a filled dot at near-full strength, softer than pure ink.
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      size.width / 2,
      Paint()..color = color.withAlpha(230),
    );
  }

  @override
  bool shouldRepaint(_NoteDotPainter old) => old.color != color;
}

/// A tiny pebble: an irregular filled quadrilateral, nudged by the same
/// seeded hand as the app's icons so no two stones sit exactly alike.
class _StoneMarkPainter extends CustomPainter {
  final Color color;
  final int seed;
  const _StoneMarkPainter({required this.color, required this.seed});

  @override
  void paint(Canvas canvas, Size size) {
    final rand = math.Random(seed);
    final w = size.width;
    final h = size.height;
    Offset n(double x, double y) => Offset(
          x + (rand.nextDouble() - 0.5) * w * 0.14,
          y + (rand.nextDouble() - 0.5) * h * 0.14,
        );

    final path = Path()
      ..moveTo(n(w * 0.5, h * 0.08).dx, n(w * 0.5, h * 0.08).dy)
      ..quadraticBezierTo(
        n(w * 0.95, h * 0.3).dx, n(w * 0.95, h * 0.3).dy,
        n(w * 0.78, h * 0.85).dx, n(w * 0.85, h * 0.85).dy,
      )
      ..quadraticBezierTo(
        n(w * 0.4, h * 1.05).dx, n(w * 0.4, h * 1.05).dy,
        n(w * 0.18, h * 0.82).dx, n(w * 0.82, h * 0.82).dy,
      )
      ..quadraticBezierTo(
        n(w * 0.02, h * 0.35).dx, n(w * 0.02, h * 0.35).dy,
        w * 0.5, h * 0.08,
      )
      ..close();

    canvas.drawPath(path, Paint()..color = color.withAlpha(220));
  }

  @override
  bool shouldRepaint(_StoneMarkPainter old) =>
      old.color != color || old.seed != seed;
}

/// The short imperfect link between two day marks on the trail.
class TrailLink extends StatelessWidget {
  final Color color;
  final double height;
  const TrailLink({super.key, required this.color, this.height = 10.0});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: CustomPaint(
        size: Size(6.0, height),
        painter: _TrailLinkPainter(color: color),
      ),
    );
  }
}

class _TrailLinkPainter extends CustomPainter {
  final Color color;
  const _TrailLinkPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withAlpha(110)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(size.width / 2 + 0.4, 0)
      ..quadraticBezierTo(
        size.width / 2 - 0.8, size.height * 0.55,
        size.width / 2 + 0.3, size.height,
      );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_TrailLinkPainter old) => old.color != color;
}
