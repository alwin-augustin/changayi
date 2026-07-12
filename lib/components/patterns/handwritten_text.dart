import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/tokens.dart';

/// Renders Chilanka handwriting text with a tiny per-seed variation so the
/// same hand feels freshly set each day. Same seed → same rendering, always.
///
/// Four bounded micro-adjustments are applied to the base [style]:
///   - line-height       ± 0.03
///   - letter-spacing    ± 0.3 logical px
///   - rotation          ± 0.4°
///   - ink hue drift     up to 12% toward `theme.textSecondary`
///
/// The clamps are intentional — callers cannot push variation past these
/// brand-safe bounds.
class HandwrittenText extends StatelessWidget {
  final String text;
  final Object seed;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  /// When false, only the style nudges apply (no rotation). Useful inside
  /// tight grid layouts where rotation could collide with neighbours.
  final bool rotate;

  /// Number of grapheme clusters to paint with ink; the rest lay out as
  /// normal but are painted transparent, so the text block never reflows
  /// while a typewriter reveal is running. Null paints everything.
  final int? visibleCharacters;

  const HandwrittenText({
    super.key,
    required this.text,
    required this.seed,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.rotate = true,
    this.visibleCharacters,
  });

  // Bounds — see plan. Keep these private so callers can't widen.
  static const double _maxLineHeightDelta = 0.03;
  static const double _maxLetterSpacingDelta = 0.3;
  static const double _maxRotationRadians = 0.4 * math.pi / 180.0; // 0.4°
  static const double _maxHueDrift = 0.12;

  /// Returns a deterministic value in [-1, 1] from [random].
  static double _signed(math.Random random) => random.nextDouble() * 2 - 1;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    final base = style ?? AppTypography.hero;
    final random = math.Random(seed.hashCode);

    final heightDelta = _signed(random) * _maxLineHeightDelta;
    final letterDelta = _signed(random) * _maxLetterSpacingDelta;
    final rotation = _signed(random) * _maxRotationRadians;
    final hueDrift = random.nextDouble() * _maxHueDrift;

    final baseHeight = base.height ?? 1.52;
    final baseLetterSpacing = base.letterSpacing ?? 0.0;
    final baseColor = base.color ?? theme.text;
    final tunedColor = Color.lerp(baseColor, theme.textSecondary, hueDrift)!;

    final tunedStyle = base.copyWith(
      height: baseHeight + heightDelta,
      letterSpacing: baseLetterSpacing + letterDelta,
      color: tunedColor,
    );

    Widget body;
    final reveal = visibleCharacters;
    if (reveal != null) {
      final clusters = text.characters;
      final shown = clusters.take(reveal).toString();
      final hidden = clusters.skip(reveal).toString();
      body = Text.rich(
        TextSpan(
          children: [
            TextSpan(text: shown),
            TextSpan(
              text: hidden,
              style: const TextStyle(color: Color(0x00000000)),
            ),
          ],
        ),
        style: tunedStyle,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
        semanticsLabel: text,
      );
    } else {
      body = Text(
        text,
        style: tunedStyle,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
        semanticsLabel: text,
      );
    }

    if (rotate && rotation != 0.0) {
      body = Transform.rotate(
        angle: rotation,
        alignment: Alignment.centerLeft,
        child: body,
      );
    }
    return body;
  }
}
