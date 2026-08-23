import 'dart:math' as math;

import 'package:flutter/rendering.dart';

/// Full-bleed paper: one flat warm tone plus a whisper of organic grain.
///
/// The texture must never be noticed before the words are — matte, low
/// contrast, non-repeating (spec §18). Grain color derives from the ink so
/// dark surfaces get pale flecks on soot without a second palette.
class PaperPainter extends CustomPainter {
  final Color paper;
  final Color ink;

  /// Deterministic source of the fleck layout. Same observation → same
  /// paper, always.
  final int seed;

  const PaperPainter({
    required this.paper,
    required this.ink,
    required this.seed,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = paper);
    _paintGrain(canvas, size, ink, seed);
  }

  static void _paintGrain(Canvas canvas, Size size, Color ink, int seed) {
    final rand = math.Random(seed);

    // Soft tonal drift: large, fainter blobs that keep the tone from
    // reading as a flat digital fill.
    final soft = Paint()..color = ink.withValues(alpha: 0.02 * 0.4);
    final softCount = (size.width * size.height) ~/ 900;
    for (int i = 0; i < softCount; i++) {
      canvas.drawCircle(
        Offset(rand.nextDouble() * size.width, rand.nextDouble() * size.height),
        1.5 + rand.nextDouble() * 3.5,
        soft,
      );
    }

    // Fine tooth: the actual paper feel.
    final fine = Paint()..color = ink.withValues(alpha: 0.02);
    final fineCount = (size.width * size.height) ~/ 220;
    for (int i = 0; i < fineCount; i++) {
      canvas.drawCircle(
        Offset(rand.nextDouble() * size.width, rand.nextDouble() * size.height),
        0.5 + rand.nextDouble() * 0.9,
        fine,
      );
    }
  }

  @override
  bool shouldRepaint(covariant PaperPainter old) =>
      old.paper != paper || old.ink != ink || old.seed != seed;
}
