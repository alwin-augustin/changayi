import 'package:flutter/material.dart';

/// TornDivider — a deckled, torn-paper edge.
///
/// A full-width strip whose lower band is the torn-away paper, met by an
/// irregular hand-ripped edge with a soft drop of shadow. Separates the page
/// proper from a footer band (the saved-stone shelf), the way a notebook page
/// is torn across. Ported from `TornDivider.jsx` (authored on a 1200×60
/// viewBox; the path below is the irregular ripped edge).
class TornDivider extends StatelessWidget {
  final double height;
  final Color band;

  const TornDivider({
    super.key,
    this.height = 30.0,
    required this.band,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: CustomPaint(
        painter: _TornDividerPainter(band: band),
        size: Size(double.infinity, height),
      ),
    );
  }
}

class _TornDividerPainter extends CustomPainter {
  final Color band;

  _TornDividerPainter({required this.band});

  @override
  void paint(Canvas canvas, Size size) {
    // Stretch the 1200×60 authored edge to the full width (non-uniform, like
    // preserveAspectRatio="none").
    final double sx = size.width / 1200.0;
    final double sy = size.height / 60.0;
    canvas.save();
    canvas.scale(sx, sy);

    final Path edge = Path()
      ..moveTo(0, 26)
      ..cubicTo(40, 18, 70, 30, 110, 24)
      ..cubicTo(150, 18, 180, 34, 230, 28)
      ..cubicTo(280, 22, 300, 12, 350, 20)
      ..cubicTo(400, 28, 430, 16, 480, 22)
      ..cubicTo(540, 29, 560, 14, 610, 19)
      ..cubicTo(660, 24, 690, 34, 740, 27)
      ..cubicTo(790, 20, 815, 12, 865, 21)
      ..cubicTo(915, 30, 945, 18, 1000, 24)
      ..cubicTo(1055, 30, 1085, 16, 1130, 23)
      ..cubicTo(1165, 28, 1185, 20, 1200, 25)
      ..lineTo(1200, 60)
      ..lineTo(0, 60)
      ..close();

    // Soft drop shadow under the torn edge.
    canvas.drawPath(
      edge.shift(const Offset(0, 1.5)),
      Paint()
        ..color = const Color(0x1A211D17)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.2),
    );

    canvas.drawPath(edge, Paint()..color = band);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TornDividerPainter old) => old.band != band;
}
