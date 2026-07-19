import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../theme/tokens.dart';
import '../core/app_hand_icon.dart';

/// The shared observation as a physical object: today's page torn out of the
/// notebook. The slip is rendered off-screen on a fully transparent canvas and
/// captured to a PNG when the user shares — the torn paper *is* the image,
/// with no desk colour behind it. See the design reference at
/// `design/share-card-reference.html`.
///
/// The card is laid out directly in output pixels and captured at pixelRatio
/// 1.0, so every measurement below is an exact pixel of the shared image. Its
/// height follows the observation — the slip grows so the full text always
/// fits. It deliberately ignores the active theme: the shared page is always
/// the paper slip, whatever surface the app is currently written on. No
/// buttons, badges or links — the attribution line is the only mention of the
/// app.
class ShareCard extends StatelessWidget {
  /// The observation text; embedded line breaks are the authored phrases.
  /// A phrase longer than the measure wraps rather than being cut off.
  final String text;

  /// The date shown in the editorial column.
  final DateTime date;

  /// Stable per-observation seed so the torn edges and grain hold still
  /// across recaptures of the same observation.
  final Object seed;

  /// Output width in pixels — the slip plus a transparent margin that keeps
  /// the tear-outs, drop shadow and slight rotation inside the capture.
  /// Height is intrinsic: the slip grows with the observation.
  static const double width = _sheetWidth + 2 * _margin;
  static const double pixelRatio = 1.0;

  // Materials with no app-token equivalent (the sheet itself is
  // AppColors.paper100; ink roles come from AppColors).
  static const Color _eraser = Color(0xFFD7D0C4);
  static const Color _pencil = Color(0xFF625B52);

  // Sheet geometry.
  static const double _sheetWidth = 880.0;
  static const double _tearDepth = 34.0;
  static const double _margin = 56.0;
  static const EdgeInsets _sheetPadding = EdgeInsets.fromLTRB(
    84.0,
    88.0,
    84.0,
    64.0,
  );
  static const double _measure =
      _sheetWidth - 84.0 * 2; // content width inside the slip

  const ShareCard({
    super.key,
    required this.text,
    required this.date,
    required this.seed,
  });

  @override
  Widget build(BuildContext context) {
    final lines = text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList(growable: false);
    final observationStyle = _fittedObservationStyle(lines);

    // Material(transparency) so text styles resolve on their own even when the
    // off-screen boundary has no Material ancestor (no yellow debug underline).
    // Nothing paints outside the slip, so the margin captures as transparent
    // pixels — the shared PNG is the torn paper alone.
    return Material(
      type: MaterialType.transparency,
      child: Padding(
        padding: const EdgeInsets.all(_margin),
        child: Transform.rotate(
          angle: -0.5 * math.pi / 180.0,
          child: SizedBox(
            width: _sheetWidth,
            child: CustomPaint(
              painter: _PaperSlipPainter(seed: seed.hashCode),
              child: Padding(
                padding: _sheetPadding,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _DateColumn(date: date),
                    const SizedBox(height: AppPrinciples.silence),
                    for (final line in lines)
                      Text(line, style: observationStyle),
                    const SizedBox(height: AppPrinciples.silence),
                    Text(
                      '— ചങ്ങായി',
                      style: const TextStyle(
                        fontFamily: AppTypography.fontHand,
                        fontSize: 34.0,
                        height: 1.4,
                        color: AppColors.ink700,
                      ),
                    ),
                    const SizedBox(height: 84.0),
                    CustomPaint(
                      size: const Size(_measure, 10.0),
                      painter: _ScratchPainter(seed: seed.hashCode),
                    ),
                    const SizedBox(height: 40.0),
                    const _Footer(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The observation hand at 46px, shrunk uniformly until the longest authored
  /// phrase fits the measure. Shrinking stops at 34px so the hand stays
  /// legible; a phrase still wider than the measure at that size wraps instead
  /// of being cut — the full observation is always shown.
  TextStyle _fittedObservationStyle(List<String> lines) {
    TextStyle styleAt(double size) => TextStyle(
      fontFamily: AppTypography.fontHand,
      fontSize: size,
      height: 1.85,
      color: AppColors.ink900,
    );

    double widthAt(double size) {
      double widest = 0;
      for (final line in lines) {
        final painter = TextPainter(
          text: TextSpan(text: line, style: styleAt(size)),
          maxLines: 1,
          textDirection: ui.TextDirection.ltr,
        )..layout();
        widest = math.max(widest, painter.width);
      }
      return widest;
    }

    double size = 46.0;
    final widest = widthAt(size);
    if (widest > _measure) {
      // First guess by ratio, then nudge down for shaping differences.
      size = math.max(34.0, size * _measure / widest);
      while (size > 34.0 && widthAt(size) > _measure) {
        size -= 0.5;
      }
    }
    return styleAt(size);
  }
}

/// Editorial date column — month over day over weekday, top-left of the slip.
class _DateColumn extends StatelessWidget {
  final DateTime date;

  const _DateColumn({required this.date});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          DateFormat('MMM', 'en_US').format(date).toUpperCase(),
          style: TextStyle(
            fontFamily: 'Manjari',
            fontSize: 24.0,
            height: 1.0,
            letterSpacing: 24.0 * 0.14,
            color: AppColors.ink300,
          ),
        ),
        const SizedBox(height: 10.0),
        Text(
          DateFormat('d', 'en_US').format(date),
          style: const TextStyle(
            fontFamily: 'Manjari',
            fontWeight: FontWeight.w700,
            fontSize: 64.0,
            height: 1.0,
            color: AppColors.ink900,
          ),
        ),
        const SizedBox(height: 10.0),
        Text(
          DateFormat('EEE', 'en_US').format(date),
          style: const TextStyle(
            fontFamily: 'Manjari',
            fontSize: 24.0,
            height: 1.0,
            color: AppColors.ink300,
          ),
        ),
      ],
    );
  }
}

/// Attribution line and the pencil cairn — the only mention of the app.
class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Text.rich(
            const TextSpan(
              children: [
                TextSpan(
                  text: 'ചങ്ങായി',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink700,
                  ),
                ),
                TextSpan(
                  text: ' ആപ്പിൽ നിന്ന്\nഒരു ദിവസം. ഒരു ചെറിയ കുറിപ്പ്.',
                ),
              ],
            ),
            style: const TextStyle(
              fontFamily: 'Manjari',
              fontSize: 26.0,
              height: 1.55,
              color: AppColors.ink500,
            ),
          ),
        ),
        const SizedBox(width: 40.0),
        Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: const [
            AppHandIcon(
              AppHandIconData.cairn,
              size: 52.0,
              color: ShareCard._pencil,
            ),
            SizedBox(height: 6.0),
            Text(
              'changayi',
              style: TextStyle(
                fontFamily: AppTypography.fontHand,
                fontSize: 22.0,
                height: 1.2,
                color: AppColors.ink300,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// The notebook desk: flat colour with a faint speckled grain. Two octaves of
/// seeded speckles — sparse soft blotches under a fine dust — stand in for the
/// reference's fractal-noise texture.
class _GrainPainter extends CustomPainter {
  final Color color;
  final Color grain;
  final int seed;

  const _GrainPainter({
    required this.color,
    required this.grain,
    required this.seed,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = color);
    _paintGrain(canvas, size, grain, seed);
  }

  static void _paintGrain(Canvas canvas, Size size, Color grain, int seed) {
    final rand = math.Random(seed);
    final soft = Paint()..color = grain.withValues(alpha: grain.a * 0.4);
    for (int i = 0; i < (size.width * size.height) ~/ 900; i++) {
      canvas.drawCircle(
        Offset(rand.nextDouble() * size.width, rand.nextDouble() * size.height),
        1.5 + rand.nextDouble() * 3.5,
        soft,
      );
    }
    final fine = Paint()..color = grain;
    for (int i = 0; i < (size.width * size.height) ~/ 220; i++) {
      canvas.drawCircle(
        Offset(rand.nextDouble() * size.width, rand.nextDouble() * size.height),
        0.5 + rand.nextDouble() * 0.9,
        fine,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GrainPainter old) =>
      old.color != color || old.grain != grain || old.seed != seed;
}

/// The paper slip: deckled tear-outs beyond the top and bottom of the content
/// box, a soft drop shadow, and its own quieter grain. The tear path is a
/// seeded random walk, so the same observation always tears the same way.
class _PaperSlipPainter extends CustomPainter {
  final int seed;

  const _PaperSlipPainter({required this.seed});

  @override
  void paint(Canvas canvas, Size size) {
    final path = _slipPath(size);

    canvas.drawPath(
      path.shift(const Offset(0, 3)),
      Paint()
        ..color = const Color(0xFF1D1A17).withValues(alpha: 0.13)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.5),
    );
    canvas.drawPath(path, Paint()..color = AppColors.paper100);

    canvas.save();
    canvas.clipPath(path);
    _GrainPainter._paintGrain(
      canvas,
      Size(size.width, size.height + 2 * ShareCard._tearDepth),
      AppColors.ink900.withValues(alpha: 0.02),
      seed + 1,
    );
    canvas.restore();
  }

  /// Straight left/right cuts; irregular tears above y=0 and below y=h.
  Path _slipPath(Size size) {
    final rand = math.Random(seed);
    final path = Path();
    final top = _tearOffsets(rand, size.width);
    final bottom = _tearOffsets(rand, size.width);

    path.moveTo(0, -top.first);
    for (int i = 1; i < top.length; i++) {
      path.lineTo(size.width * i / (top.length - 1), -top[i]);
    }
    for (int i = bottom.length - 1; i >= 0; i--) {
      path.lineTo(
        size.width * i / (bottom.length - 1),
        size.height + bottom[i],
      );
    }
    path.close();
    return path;
  }

  /// Deckle depths: a coarse random walk (the tear) with fine jitter on top
  /// (the fibres), clamped inside the tear band.
  List<double> _tearOffsets(math.Random rand, double width) {
    final steps = (width / 9.0).round();
    var coarse = 6.0 + rand.nextDouble() * 22.0;
    return List<double>.generate(steps + 1, (i) {
      coarse = (coarse + (rand.nextDouble() - 0.5) * 11.0).clamp(
        2.0,
        ShareCard._tearDepth - 3.0,
      );
      final fibre = (rand.nextDouble() - 0.5) * 5.0;
      return (coarse + fibre).clamp(0.0, ShareCard._tearDepth);
    });
  }

  @override
  bool shouldRepaint(covariant _PaperSlipPainter old) => old.seed != seed;
}

/// The footer's hairline: one eraser-coloured pencil pass with a hand's drift,
/// not a ruled border.
class _ScratchPainter extends CustomPainter {
  final int seed;

  const _ScratchPainter({required this.seed});

  @override
  void paint(Canvas canvas, Size size) {
    final rand = math.Random(seed);
    final phase = rand.nextDouble() * math.pi * 2;
    final mid = size.height / 2;
    final path = Path()..moveTo(0, mid);
    for (double x = 6.0; x <= size.width; x += 6.0) {
      path.lineTo(
        x,
        mid +
            math.sin(x / 47.0 + phase) * 1.6 +
            math.sin(x / 13.0 + phase * 2) * 0.7,
      );
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = ShareCard._eraser
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(covariant _ScratchPainter old) => old.seed != seed;
}
