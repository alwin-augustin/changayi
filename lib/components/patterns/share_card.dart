import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../models/observation.dart';
import '../../models/presentation.dart';
import '../../composition/alignment.dart';
import '../../composition/resolver.dart';
import '../../composition/resolved.dart';
import '../../composition/vocabulary.dart';
import '../../composition/marks.dart';
import '../../theme/tokens.dart';
import '../core/changayi_logo.dart';

enum ShareMood { paper, charcoal }

class ShareCard extends StatelessWidget {
  final Observation observation;
  final Object seed;
  final ShareMood mood;

  static const double outputWidth = 1080.0;
  static const double pixelRatio = 1.0;

  /// Nominal composition box handed to the resolver. Families inset their
  /// text column inside this box via their margin tokens.
  static const double _compositionBox = 800.0;
  static const double _minColumnWidth = 320.0;
  static const double _minVMat = 100.0;
  static const double _maxVMat = 240.0;
  static const double _minCanvasHeight = 900.0;
  static const double _bleed = 34.0;
  static const double _footerHeight = 100.0;
  static const double _accentGap = 40.0;
  static const double _accentHeight = 20.0;

  /// TextPainter metrics can drift a few px from the real glyph layout, so
  /// the canvas carries a small cushion the fixed gaps can borrow from.
  static const double _layoutCushion = 12.0;

  const ShareCard({
    super.key,
    required this.observation,
    required this.seed,
    this.mood = ShareMood.paper,
  });

  @override
  Widget build(BuildContext context) {
    final palette = _SharePalette.of(mood);
    final meta = observation.presentation ?? PresentationMetadata.fallback;
    final resolved = resolvePresentation(
      malayalamText: observation.content,
      meta: meta,
      availableWidth: _compositionBox,
      availableHeight: double.infinity,
      rendererType: RendererType.share,
    );

    final lines = observation.content
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList(growable: false);

    // The resolver owns the composition: column width and vertical mat come
    // from the family tokens, so every family lays out differently.
    final columnWidth = resolved.maxWidth.clamp(_minColumnWidth, _compositionBox);
    final hPadding = (outputWidth - columnWidth) / 2;
    final vMat = resolved.margins.vertical.clamp(_minVMat, _maxVMat);

    final textHeight = _measureTextHeight(lines, resolved, columnWidth);
    final hasAccent = resolved.accent != CompositionAccent.none;
    final accentBlock = hasAccent ? _accentGap + _accentHeight : 0.0;
    final textBlock = textHeight + accentBlock;

    // Letterhead composition: the text block sits at the family's vertical
    // position inside the reading area, every leftover pixel goes between
    // the text and the footer, and the wordmark stays flush on the bottom
    // mat — the logo anchors the foot of the slip no matter what.
    final closedContent =
        textBlock + AppPrinciples.silence + _footerHeight;
    final canvasHeight =
        math.max(_minCanvasHeight, closedContent + 2 * vMat + _layoutCushion);
    final freeSpace = canvasHeight - 2 * vMat - closedContent;
    final topGap = (freeSpace * resolved.verticalPosition).clamp(0.0, freeSpace);
    final midGap = freeSpace - topGap;

    return Material(
      type: MaterialType.transparency,
      child: Transform.rotate(
        angle: -0.5 * math.pi / 180.0,
        child: SizedBox(
          width: outputWidth,
          child: CustomPaint(
            painter: _PaperSlipPainter(
              canvasHeight: canvasHeight,
              seed: seed.hashCode,
              palette: palette,
            ),
            child: SizedBox(
              height: canvasHeight,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: hPadding,
                  vertical: vMat,
                ),
                child: Column(
                  crossAxisAlignment: crossAxisAlignmentFor(resolved.alignment),
                  children: [
                    SizedBox(height: topGap),
                    ...lines.map((line) => Text(
                          line,
                          textAlign: resolved.alignment,
                          style: TextStyle(
                            fontFamily: AppTypography.fontHand,
                            fontSize: resolved.fontSize,
                            height: resolved.lineHeight,
                            color: palette.ink,
                          ),
                        )),
                    if (hasAccent) ...[
                      SizedBox(height: _accentGap),
                      CompositionAccentWidget(
                        accent: resolved.accent,
                        variation: resolved.accentVariation,
                        color: palette.ink.withAlpha(100),
                      ),
                    ],
                    SizedBox(height: AppPrinciples.silence + midGap),
                    _Footer(palette: palette, mood: mood),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  double _measureTextHeight(
    List<String> lines,
    ResolvedComposition resolved,
    double maxWidth,
  ) {
    final style = TextStyle(
      fontFamily: AppTypography.fontHand,
      fontSize: resolved.fontSize,
      height: resolved.lineHeight,
    );

    double totalHeight = 0;
    for (int i = 0; i < lines.length; i++) {
      final tp = TextPainter(
        text: TextSpan(text: lines[i], style: style),
        textDirection: TextDirection.ltr,
        maxLines: null,
      )..layout(maxWidth: maxWidth);
      totalHeight += tp.height;
      if (i < lines.length - 1) {
        totalHeight += resolved.paragraphSpacing;
      }
    }
    return totalHeight;
  }

}

class _SharePalette {
  final Color sheet;
  final Color ink;
  final Color mark;
  final Color wordmark;
  final Color scratch;
  final Color grain;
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

  static final _paper = _SharePalette(
    sheet: AppColors.paper100,
    ink: AppColors.ink900,
    mark: const Color(0xFF625B52),
    wordmark: AppColors.ink300,
    scratch: const Color(0xFFD7D0C4),
    grain: AppColors.ink900.withValues(alpha: 0.02),
    shadow: const Color(0xFF1D1A17).withValues(alpha: 0.13),
  );

  static final _charcoal = _SharePalette(
    sheet: const Color(0xFF36312B),
    ink: const Color(0xFFF0EBE0),
    mark: const Color(0xFFA79E90),
    wordmark: const Color(0xFF8A8175),
    scratch: const Color(0xFF564E44),
    grain: const Color(0xFFF0EBE0).withValues(alpha: 0.03),
    shadow: const Color(0xFF0C0A08).withValues(alpha: 0.34),
  );
}

class _Footer extends StatelessWidget {
  final _SharePalette palette;
  final ShareMood mood;

  const _Footer({required this.palette, required this.mood});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // The stone itself signs the slip — branded green on paper,
          // pale stone on charcoal.
          ChangayiLogo(
            size: 48.0,
            color: mood == ShareMood.paper
                ? ChangayiLogoColor.green
                : ChangayiLogoColor.light,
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

class _PaperSlipPainter extends CustomPainter {
  final double canvasHeight;
  final int seed;
  final _SharePalette palette;

  static const Radius _corner = Radius.circular(5.0);

  const _PaperSlipPainter({
    required this.canvasHeight,
    required this.seed,
    required this.palette,
  });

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
      old.seed != seed || old.palette != palette || old.canvasHeight != canvasHeight;
}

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
