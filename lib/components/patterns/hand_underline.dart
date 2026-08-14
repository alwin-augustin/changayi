import 'package:flutter/material.dart';

/// HandUnderline — a wobbly ink stroke under a word.
///
/// The single sketched line beneath the wordmark and screen titles. Two strokes
/// overlap faintly so it reads as a real pen pass, not a border. Ported from
/// `HandUnderline.jsx` (authored on a 120×14 viewBox).
class HandUnderline extends StatelessWidget {
  final double width;
  final double height;
  final Color color;
  final double strokeWidth;

  const HandUnderline({
    super.key,
    this.width = 96.0,
    this.height = 12.0,
    required this.color,
    this.strokeWidth = 2.2,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        size: Size(width, height),
        painter: _HandUnderlinePainter(color: color, strokeWidth: strokeWidth),
      ),
    );
  }
}

class _HandUnderlinePainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  _HandUnderlinePainter({required this.color, required this.strokeWidth});

  @override
  void paint(Canvas canvas, Size size) {
    // viewBox 0 0 120 14 → scale to the requested box.
    final double sx = size.width / 120.0;
    final double sy = size.height / 14.0;
    canvas.save();
    canvas.scale(sx, sy);

    final Paint primary = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth / sx;

    final Path top = Path()
      ..moveTo(3, 8)
      ..cubicTo(26, 4, 52, 10, 78, 6)
      ..cubicTo(92, 3.8, 106, 7, 117, 5);
    canvas.drawPath(top, primary);

    final Paint secondary = Paint()
      ..color = color.withValues(alpha: color.a * 0.4)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = (strokeWidth * 0.7) / sx;

    final Path bottom = Path()
      ..moveTo(8, 10.4)
      ..cubicTo(30, 8, 60, 11.6, 90, 8.6)
      ..cubicTo(100, 7.6, 108, 9.2, 114, 8.4);
    canvas.drawPath(bottom, secondary);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _HandUnderlinePainter old) =>
      old.color != color || old.strokeWidth != strokeWidth;
}
