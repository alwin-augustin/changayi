import 'dart:ui' show Brightness;

import 'package:flutter/painting.dart';

/// The paper a card is written on. Either surface combines with any style.
enum ShareCardSurface {
  light,
  dark;

  /// The surface the app is currently dressed in — dark app themes default
  /// to dark paper, but the choice always stays with the reader.
  static ShareCardSurface fromBrightness(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;
}

/// The ink-and-paper pair actually painted, after surface resolution.
class ShareCardPalette {
  final Color paper;
  final Color ink;

  const ShareCardPalette({required this.paper, required this.ink});
}

/// Starting type size and its floor for one content-length class, in
/// output pixels on the 1080-wide canvas.
///
/// The fitter starts at [preferred] and steps down only when measurement
/// demands it, never past [min]. The floor exists so long observations get
/// composition adjustments first and smaller type last (spec §41).
class TypeBand {
  final double preferred;
  final double min;

  const TypeBand(this.preferred, this.min) : assert(preferred >= min);
}

/// Type bands by content length class. Bands are starting guidance; real
/// fitting is measured against actual Malayalam layout.
class FontSizeBands {
  final TypeBand short;
  final TypeBand medium;
  final TypeBand long;

  const FontSizeBands({
    required this.short,
    required this.medium,
    required this.long,
  });
}

/// Where one editorial group sits relative to the composition's natural
/// flow, as fractions of the canvas width/height. Deterministic per style:
/// same group index → same offset, always.
typedef GroupOffset = Offset Function(int groupIndex, int groupCount);

/// The complete composition recipe for one share-card style.
///
/// Everything a renderer needs except content: geometry is expressed in
/// normalized fractions so both canvas formats compose from one spec, and
/// typography carries the band ranges + rhythm the text fitter tunes within.
///
/// Invariants every spec must keep:
/// - exactly one background + one ink (visual restraint)
/// - footer safe area reserved before any text zone math
/// - asymmetry comes only from [groupOffset], never randomness
class ShareCardSpec {
  /// Light-surface paper tone. Dark surfaces override via [forSurface].
  final Color lightPaper;

  /// Light-surface ink. Slightly muted inks (ഓർമ്മ) set this softer.
  final Color lightInk;

  /// Side margin as a fraction of canvas width.
  final double hMargin;

  /// Top margin as a fraction of canvas height.
  final double topMargin;

  /// Bottom strip reserved for the logo signature, as a fraction of canvas
  /// height. Text never enters it.
  final double footerSafeArea;

  /// Editorial alignment of the observation block.
  final TextAlign alignment;

  /// Optical vertical anchor of the content block inside the free zone:
  /// 0 hugs the top margin, 1 sits just above the footer. Values below 0.5
  /// place the block slightly above center — where Malayalam glyph mass
  /// reads best.
  final double verticalPosition;

  /// Breathing after the greeting line ("ചങ്ങായി,"), as a multiple of the
  /// pause gap. 1.0 means the greeting gets an ordinary paragraph pause;
  /// താൾ uses more, treating the greeting like a letter's salutation.
  final double greetingGapScale;

  /// Preferred gap between editorial groups (`\n\n` boundaries), as a
  /// multiple of line height. Line breaks inside a group flow at line
  /// height itself.
  final double pauseGapScale;

  /// The floor [pauseGapScale] may compress to before the fitter is allowed
  /// to touch font size.
  final double minPauseGapScale;

  /// Base line height. Compressible toward [lineHeightMin] only after gaps
  /// have reached their floor.
  final double lineHeight;
  final double lineHeightMin;

  /// Type bands per content-length class.
  final FontSizeBands bands;

  /// Optional deterministic per-group displacement (fractions of canvas
  /// width/height). This is how ഒഴുക്ക് flows and കുറിപ്പ് drifts — subtle,
  /// fixed, and identical for identical content.
  final GroupOffset? groupOffset;

  /// Logo mark size in pixels on the 1080-wide scale. Consistent across
  /// styles by design: the signature does not move around.
  final double logoSize;

  const ShareCardSpec({
    required this.lightPaper,
    required this.lightInk,
    required this.hMargin,
    required this.topMargin,
    required this.footerSafeArea,
    required this.alignment,
    required this.verticalPosition,
    this.greetingGapScale = 1.0,
    required this.pauseGapScale,
    required this.minPauseGapScale,
    required this.lineHeight,
    required this.lineHeightMin,
    required this.bands,
    this.groupOffset,
    this.logoSize = 44.0,
  })  : assert(
          topMargin + footerSafeArea < 1.0,
          'content zone must exist between margins',
        ),
        assert(pauseGapScale >= minPauseGapScale),
        assert(lineHeight >= lineHeightMin);

  /// Resolves the palette for [surface]. Dark paper is one shared tone —
  /// warm soot, not pure black — with warm chalk-ink, per spec §44.
  ShareCardPalette paletteFor(ShareCardSurface surface) => switch (surface) {
        ShareCardSurface.light =>
          ShareCardPalette(paper: lightPaper, ink: lightInk),
        ShareCardSurface.dark => const ShareCardPalette(
            paper: Color(0xFF1A1712),
            ink: Color(0xFFF8F4ED),
          ),
      };
}
