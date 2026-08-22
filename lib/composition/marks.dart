import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'vocabulary.dart';

class _SeededRandom {
  int _state;
  _SeededRandom(int seed) : _state = seed;

  double nextDouble() {
    _state = (_state * 1103515245 + 12345) & 0x7fffffff;
    return _state / 0x7fffffff;
  }
}

class ShortRulePainter extends CustomPainter {
  final int variation;
  final Color color;

  const ShortRulePainter({
    required this.variation,
    required this.color,
  });

  static double get preferedHeight => 20.0;

  @override
  void paint(Canvas canvas, Size size) {
    final rng = _SeededRandom(variation.hashCode);
    final paint = Paint()
      ..color = color.withAlpha(90)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final w = size.width;
    final cy = size.height / 2;

    final path = Path();
    path.moveTo(w * 0.15, cy + (rng.nextDouble() - 0.5) * 3);
    path.quadraticBezierTo(
      w * 0.4,
      cy + (rng.nextDouble() - 0.5) * 4,
      w * 0.45,
      cy + (rng.nextDouble() - 0.5) * 2,
    );

    final path2 = Path();
    path2.moveTo(w * 0.5, cy + (rng.nextDouble() - 0.5) * 3);
    path2.quadraticBezierTo(
      w * 0.7,
      cy + (rng.nextDouble() - 0.5) * 3,
      w * 0.85,
      cy + (rng.nextDouble() - 0.5) * 2,
    );

    canvas.drawPath(path, paint);
    canvas.drawPath(path2, paint);
  }

  @override
  bool shouldRepaint(ShortRulePainter oldDelegate) =>
      oldDelegate.variation != variation || oldDelegate.color != color;
}

class InkDotPainter extends CustomPainter {
  final Color color;

  const InkDotPainter({required this.color});

  static double get size => 6.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withAlpha(120)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      size.width / 2,
      paint,
    );
  }

  @override
  bool shouldRepaint(InkDotPainter oldDelegate) => oldDelegate.color != color;
}

class SmallInkMarkPainter extends CustomPainter {
  final int variation;
  final Color color;

  const SmallInkMarkPainter({
    required this.variation,
    required this.color,
  });

  static double get size => 12.0;

  @override
  void paint(Canvas canvas, Size size) {
    final rng = _SeededRandom(variation.hashCode);
    final paint = Paint()
      ..color = color.withAlpha(110)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2 - 2;

    path.moveTo(cx - r * 0.6 + (rng.nextDouble() - 0.5) * 2,
        cy - r * 0.2 + (rng.nextDouble() - 0.5) * 2);
    path.quadraticBezierTo(
      cx + (rng.nextDouble() - 0.5) * 2,
      cy + r * 0.6 + (rng.nextDouble() - 0.5) * 2,
      cx + r * 0.5 + (rng.nextDouble() - 0.5) * 2,
      cy + (rng.nextDouble() - 0.5) * 2,
    );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(SmallInkMarkPainter oldDelegate) =>
      oldDelegate.variation != variation || oldDelegate.color != color;
}

class CompositionAccentWidget extends StatelessWidget {
  final CompositionAccent accent;
  final int variation;
  final Color color;

  const CompositionAccentWidget({
    super.key,
    required this.accent,
    required this.variation,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return switch (accent) {
      CompositionAccent.rule => SizedBox(
          height: ShortRulePainter.preferedHeight,
          width: double.infinity,
          child: CustomPaint(
            painter: ShortRulePainter(variation: variation, color: color),
          ),
        ),
      CompositionAccent.shortMark => SizedBox(
          height: SmallInkMarkPainter.size,
          width: SmallInkMarkPainter.size,
          child: CustomPaint(
            painter: SmallInkMarkPainter(variation: variation, color: color),
          ),
        ),
      CompositionAccent.dot => SizedBox(
          height: InkDotPainter.size,
          width: InkDotPainter.size,
          child: CustomPaint(painter: InkDotPainter(color: color)),
        ),
      CompositionAccent.none => const SizedBox.shrink(),
    };
  }
}
