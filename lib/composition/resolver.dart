import 'package:flutter/painting.dart';

import 'families.dart';
import 'resolved.dart';
import 'vocabulary.dart';
import '../models/presentation.dart';

const _minHomeFontSize = 18.0;
const _minShareFontSize = 24.0;
const _minLineHeight = 1.4;

ResolvedComposition resolvePresentation({
  required String malayalamText,
  required PresentationMetadata meta,
  required double availableWidth,
  required double availableHeight,
  required RendererType rendererType,
}) {
  final family = _parseFamily(meta.family);
  final scale = _parseScale(meta.scale);
  final variation = meta.variation.clamp(0, 3);

  final composed = buildFamilyTemplate(
    family: family,
    scale: scale,
    rendererType: rendererType,
    variation: variation,
  );

  final textToMeasure = malayalamText.trim().isEmpty ? '.' : malayalamText;

  final minFontSize =
      rendererType == RendererType.share ? _minShareFontSize : _minHomeFontSize;

  final measuredWidth =
      (availableWidth - composed.margins.horizontal).clamp(100.0, composed.maxWidth);

  int fontSize = composed.fontSize.round();

  while (fontSize > minFontSize) {
    final height = _measureText(
      text: textToMeasure,
      fontSize: fontSize.toDouble(),
      lineHeight: composed.lineHeight,
      maxWidth: measuredWidth,
    );

    if (height <= availableHeight || rendererType == RendererType.share) {
      break;
    }

    fontSize -= 2;
  }

  if (fontSize < minFontSize && rendererType == RendererType.home) {
    fontSize = minFontSize.round();
  }

  final overflowAllowed =
      rendererType == RendererType.home && fontSize <= minFontSize;

  final lineHeight =
      overflowAllowed ? _minLineHeight : composed.lineHeight;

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
    overflowAllowed: overflowAllowed,
  );
}

double _measureText({
  required String text,
  required double fontSize,
  required double lineHeight,
  required double maxWidth,
}) {
  final tp = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: 'Chilanka',
        fontSize: fontSize,
        height: lineHeight,
      ),
    ),
    textDirection: TextDirection.ltr,
    maxLines: null,
  )..layout(maxWidth: maxWidth);
  return tp.height;
}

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
