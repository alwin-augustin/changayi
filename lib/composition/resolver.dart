import 'package:flutter/painting.dart';

import 'families.dart';
import 'marks.dart';
import 'motifs.dart';
import 'resolved.dart';
import 'vocabulary.dart';
import '../models/presentation.dart';

const _minHomeFontSize = 18.0;
const _minShareFontSize = 24.0;
const _minLineHeight = 1.4;
const _homeMotifHeight = 88.0;

ResolvedComposition resolvePresentation({
  required String malayalamText,
  required PresentationMetadata meta,
  required double availableWidth,
  required double availableHeight,
  required RendererType rendererType,
  List<String> tags = const [],
  String? category,
  TextScaler textScaler = TextScaler.noScaling,
  double fontScaleMultiplier = 1.0,
}) {
  final family = _parseFamily(meta.family);
  final scale = _parseScale(meta.scale);
  final variation = meta.variation.clamp(0, 3);
  final motif = resolveMotifFor(
    tags: tags,
    content: malayalamText,
    category: category,
    explicitMotif: meta.motif,
  );

  final composed = buildFamilyTemplate(
    family: family,
    scale: scale,
    rendererType: rendererType,
    variation: variation,
  );

  final textToMeasure = malayalamText.trim().isEmpty ? '.' : malayalamText;

  final minFontSize = rendererType == RendererType.share
      ? _minShareFontSize
      : _minHomeFontSize;

  final measuredWidth = (availableWidth - composed.margins.horizontal).clamp(
    100.0,
    composed.maxWidth,
  );

  int fontSize = (composed.fontSize * fontScaleMultiplier).round();

  // The home renderer stacks a vertical-position spacer above the text and,
  // when a motif or accent is present, a paragraph gap plus the mark below it.
  // Reserve that room so the fit check matches what is actually laid out.
  final reservedTop = rendererType == RendererType.home
      ? composed.verticalPosition * availableHeight * 0.3
      : 0.0;
  final hasMark = motif != null || composed.accent != CompositionAccent.none;
  final markHeight = motif != null
      ? _homeMotifHeight
      : _accentHeightFor(composed.accent);
  final markGap =
      composed.paragraphSpacing > 0 ? composed.paragraphSpacing : 14.0;
  final reservedBottom =
      rendererType == RendererType.home && hasMark ? markGap + markHeight : 0.0;
  final fitHeight = (availableHeight - reservedTop - reservedBottom)
      .clamp(0.0, availableHeight);

  // TextPainter's metrics drift a few pixels from the real glyph layout, so
  // require a small cushion before declaring a size a fit.
  const fitSafetyPad = 16.0;

  while (fontSize > minFontSize) {
    final height = _measureText(
      text: textToMeasure,
      fontSize: fontSize.toDouble(),
      lineHeight: composed.lineHeight,
      maxWidth: measuredWidth,
      textScaler: textScaler,
    );

    if (height + fitSafetyPad <= fitHeight ||
        rendererType == RendererType.share) {
      break;
    }

    fontSize -= 2;
  }

  if (fontSize < minFontSize && rendererType == RendererType.home) {
    fontSize = minFontSize.round();
  }

  final overflowAllowed =
      rendererType == RendererType.home && fontSize <= minFontSize;

  final lineHeight = overflowAllowed ? _minLineHeight : composed.lineHeight;

  return ResolvedComposition(
    family: composed.family,
    fontSize: fontSize.toDouble(),
    lineHeight: lineHeight,
    maxWidth: measuredWidth,
    alignment: composed.alignment,
    margins: composed.margins,
    verticalPosition: composed.verticalPosition,
    accent: composed.accent,
    accentVariation: composed.accentVariation,
    paragraphSpacing: composed.paragraphSpacing,
    tailGap: hasMark ? markGap : 0.0,
    overflowAllowed: overflowAllowed,
    motif: motif,
  );
}

double _measureText({
  required String text,
  required double fontSize,
  required double lineHeight,
  required double maxWidth,
  TextScaler textScaler = TextScaler.noScaling,
}) {
  // AppTypography.hand nudges line-height (±0.03) and letter-spacing (±0.25)
  // daily, and HandwrittenText adds another per-seed nudge (±0.03, ±0.3);
  // measure at the combined ceiling so non-scrolling fit checks never clip.
  final tp = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: 'Chilanka',
        fontSize: fontSize,
        height: lineHeight + 0.06,
        letterSpacing: 0.55,
      ),
    ),
    textDirection: TextDirection.ltr,
    textScaler: textScaler,
    maxLines: null,
  )..layout(maxWidth: maxWidth);
  final height = tp.height;
  tp.dispose();
  return height;
}

double _accentHeightFor(CompositionAccent accent) => switch (accent) {
  CompositionAccent.rule => ShortRulePainter.preferedHeight,
  CompositionAccent.shortMark => SmallInkMarkPainter.size,
  CompositionAccent.dot => InkDotPainter.size,
  CompositionAccent.none => 0.0,
};

CompositionFamily _parseFamily(String value) {
  for (final f in CompositionFamily.values) {
    if (f.name == value) return f;
  }
  return CompositionFamily.balanced;
}

CompositionScale _parseScale(String value) {
  for (final s in CompositionScale.values) {
    if (s.name == value) return s;
  }
  return CompositionScale.medium;
}
