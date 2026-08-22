import 'package:flutter/painting.dart';
import 'vocabulary.dart';
import 'resolved.dart';

double _scaleBase(double base, CompositionScale scale) => switch (scale) {
      CompositionScale.small => base - 6,
      CompositionScale.medium => base,
      CompositionScale.large => base + 6,
    };

double _lineHeightFor(CompositionLineSpacing s) => switch (s) {
      CompositionLineSpacing.tight => 1.4,
      CompositionLineSpacing.normal => 1.55,
      CompositionLineSpacing.loose => 1.75,
      CompositionLineSpacing.veryLoose => 2.0,
    };

double _verticalPositionFor(CompositionPosition p, RendererType type) =>
    switch (p) {
      CompositionPosition.upper => type == RendererType.share ? 0.15 : 0.05,
      CompositionPosition.center => 0.5,
      CompositionPosition.lower => 0.85,
      CompositionPosition.inset => 0.35,
    };

TextAlign _textAlignFor(CompositionAlignment a) => switch (a) {
      CompositionAlignment.left => TextAlign.left,
      CompositionAlignment.centerLeft => TextAlign.left,
      CompositionAlignment.center => TextAlign.center,
    };

class _FamilyTokens {
  final double shareBase;
  final double homeBase;
  final CompositionAlignment alignment;
  final CompositionPosition position;
  final CompositionLineSpacing spacing;
  final CompositionAccent accent;
  final double hMarginShare;
  final double hMarginHome;
  final double vMarginShare;
  final double vMarginHome;
  final double paraSpacing;

  const _FamilyTokens({
    required this.shareBase,
    required this.homeBase,
    required this.alignment,
    required this.position,
    required this.spacing,
    required this.accent,
    this.hMarginShare = 140.0,
    this.hMarginHome = 24.0,
    this.vMarginShare = 120.0,
    this.vMarginHome = 0.0,
    this.paraSpacing = 0.0,
  });
}

const _tokens = <CompositionFamily, _FamilyTokens>{
  CompositionFamily.quiet: _FamilyTokens(
    shareBase: 42,
    homeBase: 34,
    alignment: CompositionAlignment.centerLeft,
    position: CompositionPosition.upper,
    spacing: CompositionLineSpacing.veryLoose,
    accent: CompositionAccent.rule,
    hMarginShare: 140.0,
    hMarginHome: 24.0,
    vMarginShare: 160.0,
    vMarginHome: 0.0,
    paraSpacing: 16.0,
  ),
  CompositionFamily.balanced: _FamilyTokens(
    shareBase: 38,
    homeBase: 30,
    alignment: CompositionAlignment.left,
    position: CompositionPosition.center,
    spacing: CompositionLineSpacing.normal,
    accent: CompositionAccent.none,
  ),
  CompositionFamily.dense: _FamilyTokens(
    shareBase: 30,
    homeBase: 24,
    alignment: CompositionAlignment.center,
    position: CompositionPosition.center,
    spacing: CompositionLineSpacing.tight,
    accent: CompositionAccent.none,
    hMarginShare: 160.0,
    hMarginHome: 24.0,
  ),
  CompositionFamily.open: _FamilyTokens(
    shareBase: 36,
    homeBase: 28,
    alignment: CompositionAlignment.left,
    position: CompositionPosition.center,
    spacing: CompositionLineSpacing.loose,
    accent: CompositionAccent.dot,
    vMarginShare: 180.0,
    paraSpacing: 8.0,
  ),
  CompositionFamily.split: _FamilyTokens(
    shareBase: 36,
    homeBase: 28,
    alignment: CompositionAlignment.left,
    position: CompositionPosition.center,
    spacing: CompositionLineSpacing.normal,
    accent: CompositionAccent.none,
    paraSpacing: 32.0,
  ),
  CompositionFamily.pause: _FamilyTokens(
    shareBase: 34,
    homeBase: 26,
    alignment: CompositionAlignment.left,
    position: CompositionPosition.upper,
    spacing: CompositionLineSpacing.veryLoose,
    accent: CompositionAccent.none,
    vMarginShare: 200.0,
    vMarginHome: 0.0,
    paraSpacing: 24.0,
  ),
  CompositionFamily.offset: _FamilyTokens(
    shareBase: 36,
    homeBase: 28,
    alignment: CompositionAlignment.centerLeft,
    position: CompositionPosition.center,
    spacing: CompositionLineSpacing.normal,
    accent: CompositionAccent.none,
    hMarginShare: 100.0,
    hMarginHome: 48.0,
  ),
  CompositionFamily.margin: _FamilyTokens(
    shareBase: 34,
    homeBase: 26,
    alignment: CompositionAlignment.left,
    position: CompositionPosition.center,
    spacing: CompositionLineSpacing.normal,
    accent: CompositionAccent.rule,
    hMarginShare: 80.0,
    hMarginHome: 16.0,
  ),
  CompositionFamily.stacked: _FamilyTokens(
    shareBase: 32,
    homeBase: 26,
    alignment: CompositionAlignment.center,
    position: CompositionPosition.center,
    spacing: CompositionLineSpacing.normal,
    accent: CompositionAccent.none,
    paraSpacing: 4.0,
  ),
  CompositionFamily.rule: _FamilyTokens(
    shareBase: 34,
    homeBase: 28,
    alignment: CompositionAlignment.left,
    position: CompositionPosition.center,
    spacing: CompositionLineSpacing.normal,
    accent: CompositionAccent.shortMark,
  ),
  CompositionFamily.quietAccent: _FamilyTokens(
    shareBase: 42,
    homeBase: 34,
    alignment: CompositionAlignment.centerLeft,
    position: CompositionPosition.upper,
    spacing: CompositionLineSpacing.loose,
    accent: CompositionAccent.dot,
    hMarginShare: 140.0,
    hMarginHome: 24.0,
    vMarginShare: 160.0,
  ),
  CompositionFamily.longRead: _FamilyTokens(
    shareBase: 38,
    homeBase: 28,
    alignment: CompositionAlignment.left,
    position: CompositionPosition.center,
    spacing: CompositionLineSpacing.tight,
    accent: CompositionAccent.none,
    hMarginShare: 140.0,
    hMarginHome: 24.0,
    paraSpacing: 4.0,
  ),
};

ResolvedComposition buildFamilyTemplate({
  required CompositionFamily family,
  required CompositionScale scale,
  required RendererType rendererType,
  required int variation,
}) {
  final t = _tokens[family]!;
  final isShare = rendererType == RendererType.share;
  final baseSize = isShare ? t.shareBase : t.homeBase;
  final rawFontSize = _scaleBase(baseSize, scale);
  final lineHeight = _lineHeightFor(t.spacing);
  final alignment = _textAlignFor(t.alignment);
  final vPos = _verticalPositionFor(t.position, rendererType);
  final hMargin = isShare ? t.hMarginShare : t.hMarginHome;
  final vMargin = isShare ? t.vMarginShare : t.vMarginHome;
  final paraSpacing = t.paraSpacing;

  final vNudge = (variation % 4) / 3.0 * 16.0 - 8.0;
  final hNudge = (variation % 2) / 1.0 * 8.0 - 4.0;
  final adjustedVPos = (vPos + vNudge / 600.0).clamp(0.0, 1.0);
  final adjustedHMargin = hMargin + hNudge;
  final accentVariant = variation % 3;
  final adjustedParaSpacing = paraSpacing + (variation % 3) * 2.0 - 2.0;

  return ResolvedComposition(
    family: family,
    fontSize: rawFontSize.clamp(18.0, 72.0),
    lineHeight: lineHeight,
    maxWidth: 800.0 - adjustedHMargin * 2,
    alignment: alignment,
    margins: EdgeInsets.symmetric(
      horizontal: adjustedHMargin,
      vertical: vMargin,
    ),
    verticalPosition: adjustedVPos,
    accent: t.accent,
    accentVariation: accentVariant,
    paragraphSpacing: adjustedParaSpacing.clamp(0.0, 64.0),
  );
}
