import 'package:flutter/painting.dart';

import '../domain/share_card_spec.dart';

/// ഒഴുക്ക് — flow.
///
/// A reading path that moves gently downward: each editorial group carries
/// a small horizontal offset so the page breathes left, right, left. Groups
/// stay atomic; offsets stay subtle; typography does all the work.
const ozhukkuSpec = ShareCardSpec(
  lightPaper: Color(0xFFF8F4ED), // AppColors.paper100
  lightInk: Color(0xFF211D17),
  hMargin: 0.120,
  topMargin: 0.100,
  footerSafeArea: 0.080,
  alignment: TextAlign.left,
  verticalPosition: 0.40,
  greetingGapScale: 1.4,
  pauseGapScale: 0.85,
  minPauseGapScale: 0.30,
  lineHeight: 1.50,
  lineHeightMin: 1.38,
  bands: FontSizeBands(
    short: TypeBand(74, 62),
    medium: TypeBand(63, 53),
    long: TypeBand(53, 45),
  ),
  groupOffset: _flow,
);

/// Alternating lateral drift (±~22 px at 1080), first group flush so the
/// greeting anchors the column before the flow begins.
Offset _flow(int groupIndex, int groupCount) {
  const step = 0.020;
  return Offset(switch (groupIndex % 3) { 0 => 0, 1 => step, _ => -step }, 0);
}
