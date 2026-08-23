import 'package:flutter/painting.dart';

import '../domain/share_card_spec.dart';

/// കുറിപ്പ് — a personal note.
///
/// Intimate margins and a slightly uneven vertical drift from group to
/// group, as if written across a few moments. The drift is deterministic —
/// the same note always sits the same way; "uneven" never means random.
const kurippuSpec = ShareCardSpec(
  lightPaper: Color(0xFFF1EBDF), // AppColors.paper200
  lightInk: Color(0xFF211D17),
  hMargin: 0.125,
  topMargin: 0.110,
  footerSafeArea: 0.085,
  alignment: TextAlign.left,
  verticalPosition: 0.46,
  greetingGapScale: 1.2,
  pauseGapScale: 0.75,
  minPauseGapScale: 0.25,
  lineHeight: 1.48,
  lineHeightMin: 1.36,
  bands: FontSizeBands(
    short: TypeBand(70, 60),
    medium: TypeBand(60, 50),
    long: TypeBand(50, 44),
  ),
  groupOffset: _drift,
);

/// Alternating gentle vertical drift (±~9 px at 1350): down, up, down…
/// small enough to feel like hand rhythm, not layout error.
Offset _drift(int groupIndex, int groupCount) =>
    Offset(0, groupIndex.isOdd ? -0.007 : 0.004);
