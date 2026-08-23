import 'package:flutter/painting.dart';

import '../domain/share_card_spec.dart';

/// താൾ — the canonical page.
///
/// Left editorial alignment, balanced margins, a letter's salutation given
/// its own breath before the observation, then a long silence above the
/// signature. Every other style is judged against this composition.
const thaalSpec = ShareCardSpec(
  lightPaper: Color(0xFFF8F4ED), // AppColors.paper100
  lightInk: Color(0xFF211D17), // AppColors.ink900
  hMargin: 0.110,
  topMargin: 0.095,
  footerSafeArea: 0.080,
  alignment: TextAlign.left,
  verticalPosition: 0.42,
  greetingGapScale: 1.6,
  pauseGapScale: 0.90,
  minPauseGapScale: 0.30,
  lineHeight: 1.50,
  lineHeightMin: 1.38,
  bands: FontSizeBands(
    short: TypeBand(76, 64),
    medium: TypeBand(64, 54),
    long: TypeBand(54, 46),
  ),
);
