import 'package:flutter/material.dart';

import '../../theme/tokens.dart';

/// Approved color treatments for the Changayi stone mark. The mark is not
/// freely recolorable — only these three variants may appear in the app.
enum ChangayiLogoColor {
  /// Branded green — the primary version on warm paper surfaces.
  green,

  /// Monochrome charcoal — system/utility contexts, high contrast.
  charcoal,

  /// Pale stone for dark surfaces. Same geometry; only the color changes.
  light,
}

/// The Changayi stone mark: a signature, never a navigation element.
///
/// Renders the approved master asset at logical dp — the same geometry
/// everywhere, from 16dp inline use to 96dp splash scale. Decorative by
/// default ([semanticLabel] stays null), so TalkBack announces nothing.
class ChangayiLogo extends StatelessWidget {
  final double size;
  final ChangayiLogoColor color;

  /// Only set when the mark is itself a control. Never describe the shape.
  final String? semanticLabel;

  /// Explicit re-ink for the [ChangayiLogoColor.light] variant. When null
  /// the variant follows the ambient theme; surfaces that must stay
  /// deterministic outside the widget tree (share cards) pass their own.
  final Color? tintOverride;

  static const String _greenAsset = 'assets/logo/changayi_logo_green.png';
  static const String _charcoalAsset =
      'assets/logo/changayi_logo_charcoal.png';

  const ChangayiLogo({
    super.key,
    this.size = 24.0,
    this.color = ChangayiLogoColor.green,
    this.semanticLabel,
    this.tintOverride,
  });

  /// The quiet default variant for the current surface: branded green on
  /// light materials, pale stone where the surface has gone dark.
  static ChangayiLogoColor variantFor(BuildContext context) {
    return Theme.of(context).app.bg.computeLuminance() < 0.5
        ? ChangayiLogoColor.light
        : ChangayiLogoColor.green;
  }

  @override
  Widget build(BuildContext context) {
    final String asset;
    Color? tint;

    switch (color) {
      case ChangayiLogoColor.green:
        asset = _greenAsset;
      case ChangayiLogoColor.charcoal:
        asset = _charcoalAsset;
      case ChangayiLogoColor.light:
        // The charcoal master is a flat monochrome fill, so a srcIn tint
        // re-inks it without touching the geometry.
        asset = _charcoalAsset;
        tint = tintOverride ?? Theme.of(context).app.text;
    }

    return Image.asset(
      asset,
      semanticLabel: semanticLabel,
      width: size,
      height: size,
      fit: BoxFit.contain,
      gaplessPlayback: true,
      // FilterQuality.low avoids mipmap edge-bleed artifacts with BlendMode.srcIn
      // on Impeller when downscaling to small inline sizes (26dp).
      filterQuality: FilterQuality.low,
      color: tint,
      colorBlendMode: tint == null ? null : BlendMode.srcIn,
    );
  }
}
