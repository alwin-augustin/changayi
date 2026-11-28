import 'package:flutter/painting.dart';

import '../domain/share_card_format.dart';
import '../domain/share_card_spec.dart';
import 'observation_layout.dart';

/// The measured composition the renderer paints — everything derived from
/// real Malayalam layout, nothing left for the widget tree to guess.
class FittedComposition {
  final double fontSize;
  final double lineHeight;

  /// Column width in pixels (canvas minus both horizontal margins).
  final double columnWidth;

  /// Space above the first group: top margin + optical placement of the
  /// block inside whatever room is left.
  final double blockTop;

  /// Inter-group gaps in pixels, `groups.length - 1` entries. The gap after
  /// a greeting already carries its extra breathing.
  final List<double> gaps;

  /// Per-group displacement from the style's [GroupOffset], in pixels.
  final List<Offset> groupOffsets;

  /// True only if even the absolute floor could not fit the content. Real
  /// observations never set this; tests assert it stays false.
  final bool overflowed;

  /// Vertical pixels left between the bottom edge of the text block (including
  /// any downward group offsets) and the start of the footer safe area.
  final double spaceBelow;

  /// Largest positive vertical group offset in pixels, used when placing
  /// content below the final group without overlapping translated lines.
  final double extraBottomShift;

  const FittedComposition({
    required this.fontSize,
    required this.lineHeight,
    required this.columnWidth,
    required this.blockTop,
    required this.gaps,
    required this.groupOffsets,
    required this.overflowed,
    this.spaceBelow = 0.0,
    this.extraBottomShift = 0.0,
  });
}

const _absoluteFontSizeFloor = 34.0;

/// Fits an observation onto a fixed canvas without ever rewriting it.
///
/// Order of adjustments when content does not fit (spec §41):
/// 1. compress inter-group pause gaps toward their floor,
/// 2. compress line height toward its floor,
/// 3. step font size down within the content-length band,
/// 4. only past the band floor, step toward [_absoluteFontSizeFloor].
///
/// Deterministic: identical inputs produce an identical [FittedComposition].
FittedComposition fitShareCard({
  required String content,
  required ShareCardSpec spec,
  required ShareCardFormat format,
}) {
  final layout = EditorialLayout.parse(content);
  final canvasW = format.width;
  final canvasH = format.height;

  final columnWidth = canvasW - 2 * spec.hMargin.pxOf(canvasW);
  final zoneTop = spec.topMargin.pxOf(canvasH);
  final zoneBottom = canvasH - spec.footerSafeArea.pxOf(canvasH);
  final zoneHeight = zoneBottom - zoneTop;

  if (layout.isEmpty) {
    return FittedComposition(
      fontSize: spec.bands.medium.preferred,
      lineHeight: spec.lineHeight,
      columnWidth: columnWidth,
      blockTop: zoneTop,
      gaps: const [],
      groupOffsets: const [],
      overflowed: false,
      spaceBelow: zoneHeight,
    );
  }

  final band = _bandFor(layout.writtenLength, spec);

  var fontSize = band.preferred;
  var lineHeight = spec.lineHeight;
  var pauseScale = spec.pauseGapScale;

  // Measured heights per group at the current type settings.
  List<double> measure() => [
        for (final g in layout.groups)
          _measure(g.text, fontSize, lineHeight, columnWidth)
      ];

  double totalFor(List<double> heights) {
    final gaps = _gapsFor(layout, spec, pauseScale, fontSize, lineHeight);
    return heights.fold(0.0, (a, h) => a + h) +
        gaps.fold(0.0, (a, g) => a + g);
  }

  var heights = measure();
  var total = totalFor(heights);

  // 1+2: squeeze rhythm before touching type. Gap compression and line
  // height compression are independent floors; apply both greedily.
  while (total > zoneHeight &&
      (pauseScale > spec.minPauseGapScale || lineHeight > spec.lineHeightMin)) {
    if (pauseScale > spec.minPauseGapScale) {
      pauseScale -= 0.05;
      if (pauseScale < spec.minPauseGapScale) pauseScale = spec.minPauseGapScale;
    } else {
      lineHeight -= 0.01;
      if (lineHeight < spec.lineHeightMin) lineHeight = spec.lineHeightMin;
    }
    heights = measure();
    total = totalFor(heights);
  }

  // 3: step down inside the band.
  while (total > zoneHeight && fontSize > band.min) {
    fontSize -= 2;
    if (fontSize < band.min) fontSize = band.min;
    heights = measure();
    total = totalFor(heights);
  }

  // 4: absolute floor. Pathological only — never expected with real
  // observations; kept so the fitter always terminates with a valid answer.
  var overflowed = false;
  while (total > zoneHeight && fontSize > _absoluteFontSizeFloor) {
    fontSize -= 2;
    if (fontSize < _absoluteFontSizeFloor) {
      fontSize = _absoluteFontSizeFloor;
    }
    heights = measure();
    total = totalFor(heights);
  }
  if (total > zoneHeight) overflowed = true;

  // Optical anchor: leftover room above the block follows the style's
  // vertical position, clamped to what actually exists.
  final free = (zoneHeight - total).clamp(0.0, zoneHeight);
  final blockTop =
      (zoneTop + free * spec.verticalPosition).clamp(0.0, canvasH);

  final offsets = spec.groupOffset == null
      ? List.filled(layout.groups.length, Offset.zero)
      : [
          for (var i = 0; i < layout.groups.length; i++)
            Offset(
              spec.groupOffset!(i, layout.groups.length).dx * canvasW,
              spec.groupOffset!(i, layout.groups.length).dy * canvasH,
            ),
        ];

  final extraBottomShift = offsets.fold<double>(
    0.0,
    (maxShift, offset) => offset.dy > maxShift ? offset.dy : maxShift,
  );
  final spaceBelow = (zoneBottom - (blockTop + total + extraBottomShift))
      .clamp(0.0, zoneHeight);

  return FittedComposition(
    fontSize: fontSize,
    lineHeight: lineHeight,
    columnWidth: columnWidth,
    blockTop: blockTop,
    gaps: _gapsFor(layout, spec, pauseScale, fontSize, lineHeight),
    groupOffsets: offsets,
    overflowed: overflowed,
    spaceBelow: spaceBelow,
    extraBottomShift: extraBottomShift,
  );
}

TypeBand _bandFor(int writtenChars, ShareCardSpec spec) {
  if (writtenChars <= 70) return spec.bands.short;
  if (writtenChars <= 180) return spec.bands.medium;
  return spec.bands.long;
}

List<double> _gapsFor(
  EditorialLayout layout,
  ShareCardSpec spec,
  double pauseScale,
  double fontSize,
  double lineHeight,
) {
  final lineBox = fontSize * lineHeight;
  return [
    for (var i = 0; i < layout.groups.length - 1; i++)
      lineBox *
          pauseScale *
          (i == 0 && layout.opensWithGreeting ? spec.greetingGapScale : 1.0),
  ];
}

double _measure(String text, double fontSize, double lineHeight,
    double maxWidth) {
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
  final h = tp.height;
  tp.dispose();
  return h;
}
