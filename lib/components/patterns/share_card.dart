import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../theme/tokens.dart';
import '../core/app_hand_icon.dart';

/// The two materials a shared observation can be written on. The card no
/// longer follows the app's four themes — a shared page is either the paper
/// slip or the charcoal-shaded sheet, nothing else. Charcoal exists so a
/// night-mode reader (and anyone posting to a dark Story) shares something
/// that looks like the app they are reading.
enum ShareMood { paper, charcoal }

/// The shared observation as a physical object: a page cut clean from the
/// notebook. The slip is rendered off-screen on a fully transparent canvas
/// and captured to a PNG when the user shares — the paper *is* the image, with
/// no desk colour behind it. See the design reference at
/// `design/changayi-share-card-reference.html`.
///
/// The edges are straight. A deckled tear reads as craft once and as noise by
/// the fortieth share; what carries the object across a chat thread is the
/// grain, the drop shadow and the half-degree tilt, none of which wear out.
///
/// The card carries no date. The observations are authored and timeless, and
/// a date printed on a slip re-shared months later only makes it look stale.
/// It carries one attribution — the cairn and the wordmark, centred at the
/// foot — not three.
///
/// The card is laid out directly in output pixels and captured at pixelRatio
/// 1.0, so every measurement below is an exact pixel of the shared image. Its
/// height follows the observation, but never falls below [_minReadingHeight]
/// worth of writing space: a three-word observation gets a near-square slip
/// with the text resting in the middle of it, rather than a letterbox that
/// looks top-heavy in a feed. Long observations grow the slip into portrait
/// and are never cut.
class ShareCard extends StatelessWidget {
  /// The observation text; embedded line breaks are the authored phrases.
  /// A phrase longer than the measure wraps rather than being cut off.
  final String text;

  /// Stable per-observation seed so the grain holds still across recaptures
  /// of the same observation.
  final Object seed;

  /// Which sheet the observation is written on.
  final ShareMood mood;

  /// Output width in pixels — the slip plus a transparent margin that keeps
  /// the sheet bleed, drop shadow and slight rotation inside the capture.
  /// Height is intrinsic: the slip grows with the observation.
  static const double width = _sheetWidth + 2 * _margin;
  static const double pixelRatio = 1.0;

  // Sheet geometry.
  static const double _sheetWidth = 880.0;

  /// How far the sheet extends past the content box, top and bottom. Held at
  /// the old tear depth so the shared image keeps its established proportions.
  static const double _bleed = 34.0;
  static const double _margin = 56.0;
  static const EdgeInsets _sheetPadding = EdgeInsets.fromLTRB(
    84.0,
    88.0,
    84.0,
    64.0,
  );
  static const double _measure =
      _sheetWidth - 84.0 * 2; // content width inside the slip

  /// The writing area the observation is centred in. Everything else on the
  /// slip is fixed height, so this one number sets the shortest card:
  /// 2×[_margin] + [_sheetPadding] + this + the footer stack ≈ 990px tall
  /// against a 992px width — square, the shape that survives both a feed and
  /// a chat thumbnail. Anything longer pushes the slip into portrait on its
  /// own.
  static const double _minReadingHeight = 520.0;

  /// Gap between the writing and the scratch rule, and between the rule and
  /// the mark. Fixed, because the min height above is measured against them.
  static const double _footerGap = 40.0;
  static const double _scratchHeight = 10.0;

  const ShareCard({
    super.key,
    required this.text,
    required this.seed,
    this.mood = ShareMood.paper,
  });

  @override
  Widget build(BuildContext context) {
    final palette = _SharePalette.of(mood);
    final lines = text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList(growable: false);
    final observationStyle = _fittedObservationStyle(lines, palette);

    // Material(transparency) so text styles resolve on their own even when the
    // off-screen boundary has no Material ancestor (no yellow debug underline).
    // Nothing paints outside the slip, so the margin captures as transparent
    // pixels — the shared PNG is the sheet alone.
    return Material(
      type: MaterialType.transparency,
      child: Padding(
        padding: const EdgeInsets.all(_margin),
        child: Transform.rotate(
          angle: -0.5 * math.pi / 180.0,
          child: SizedBox(
            width: _sheetWidth,
            child: CustomPaint(
              painter: _PaperSlipPainter(
                seed: seed.hashCode,
                palette: palette,
              ),
              child: Padding(
                padding: _sheetPadding,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // The writing sits in the middle of its own space, so a
                    // short observation is centred on the slip instead of
                    // hanging from the top edge.
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: _minReadingHeight,
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final line in lines)
                              Text(line, style: observationStyle),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppPrinciples.silence),
                    CustomPaint(
                      size: const Size(_measure, _scratchHeight),
                      painter: _ScratchPainter(
                        seed: seed.hashCode,
                        color: palette.scratch,
                      ),
                    ),
                    const SizedBox(height: _footerGap),
                    _Footer(palette: palette),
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
  TextStyle _fittedObservationStyle(
    List<String> lines,
    _SharePalette palette,
  ) {
    TextStyle styleAt(double size) => TextStyle(
      fontFamily: AppTypography.fontHand,
      fontSize: size,
      height: 1.85,
      color: palette.ink,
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

/// Every colour the slip is made of, for one mood. The card deliberately
/// ignores the active app theme: a shared page is its own object, and only
/// these two versions of it exist.
class _SharePalette {
  /// The sheet itself.
  final Color sheet;

  /// The observation's hand.
  final Color ink;

  /// The mark at the foot — the cairn, and the wordmark under it.
  final Color mark;
  final Color wordmark;

  /// The pencil rule above the mark.
  final Color scratch;

  /// Speckle colour, at the alpha it is painted with.
  final Color grain;

  /// The shadow the sheet casts on whatever it is pasted onto.
  final Color shadow;

  const _SharePalette({
    required this.sheet,
    required this.ink,
    required this.mark,
    required this.wordmark,
    required this.scratch,
    required this.grain,
    required this.shadow,
  });

  static _SharePalette of(ShareMood mood) => switch (mood) {
    ShareMood.paper => _paper,
    ShareMood.charcoal => _charcoal,
  };

  /// Warm notebook stock, graphite hand — the original slip.
  static final _paper = _SharePalette(
    sheet: AppColors.paper100,
    ink: AppColors.ink900,
    mark: const Color(0xFF625B52), // pencil
    wordmark: AppColors.ink300,
    scratch: const Color(0xFFD7D0C4), // eraser
    grain: AppColors.ink900.withValues(alpha: 0.02),
    shadow: const Color(0xFF1D1A17).withValues(alpha: 0.13),
  );

  /// A sheet shaded over with a charcoal stick and written in pale chalk —
  /// the same material as the app's charcoal theme, not a black card. The
  /// shadow is heavier: a dark sheet needs more separation from the light
  /// backgrounds most chat apps paste it onto.
  static final _charcoal = _SharePalette(
    sheet: const Color(0xFF36312B),
    ink: const Color(0xFFF0EBE0),
    mark: const Color(0xFFA79E90), // chalk
    wordmark: const Color(0xFF8A8175),
    scratch: const Color(0xFF564E44), // a smudge, not a rule
    grain: const Color(0xFFF0EBE0).withValues(alpha: 0.03),
    shadow: const Color(0xFF0C0A08).withValues(alpha: 0.34),
  );
}

/// The cairn and the wordmark, centred at the foot of the slip — the only
/// mention of the app on the card. No tagline, no link, no button: one mark,
/// one name.
class _Footer extends StatelessWidget {
  final _SharePalette palette;

  const _Footer({required this.palette});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          AppHandIcon(
            AppHandIconData.cairn,
            size: 52.0,
            color: palette.mark,
          ),
          const SizedBox(height: 8.0),
          Text(
            'changayi',
            style: TextStyle(
              fontFamily: AppTypography.fontHand,
              fontSize: 24.0,
              height: 1.2,
              letterSpacing: 1.2,
              color: palette.wordmark,
            ),
          ),
        ],
      ),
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

/// The paper slip: a clean-cut sheet bleeding past the top and bottom of the
/// content box, a soft drop shadow, and its own quieter grain. The corner
/// radius is deliberately tiny — enough to take the bite off a hard pixel
/// corner, not enough to read as a rounded UI card.
class _PaperSlipPainter extends CustomPainter {
  final int seed;
  final _SharePalette palette;

  static const Radius _corner = Radius.circular(5.0);

  const _PaperSlipPainter({required this.seed, required this.palette});

  @override
  void paint(Canvas canvas, Size size) {
    final path = _slipPath(size);

    canvas.drawPath(
      path.shift(const Offset(0, 3)),
      Paint()
        ..color = palette.shadow
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.5),
    );
    canvas.drawPath(path, Paint()..color = palette.sheet);

    canvas.save();
    canvas.clipPath(path);
    _GrainPainter._paintGrain(
      canvas,
      Size(size.width, size.height + 2 * ShareCard._bleed),
      palette.grain,
      seed + 1,
    );
    canvas.restore();
  }

  /// The full sheet: straight cuts on all four sides, bleeding [ShareCard._bleed]
  /// above y=0 and below y=h so the slip keeps the height it had when the
  /// edges were torn.
  Path _slipPath(Size size) => Path()
    ..addRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(
          0,
          -ShareCard._bleed,
          size.width,
          size.height + ShareCard._bleed,
        ),
        _corner,
      ),
    );

  @override
  bool shouldRepaint(covariant _PaperSlipPainter old) =>
      old.seed != seed || old.palette != palette;
}

/// The footer's hairline: one pencil pass with a hand's drift, not a ruled
/// border.
class _ScratchPainter extends CustomPainter {
  final int seed;
  final Color color;

  const _ScratchPainter({required this.seed, required this.color});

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
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(covariant _ScratchPainter old) =>
      old.seed != seed || old.color != color;
}
