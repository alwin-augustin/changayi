import 'package:flutter/painting.dart';

import '../domain/share_card_spec.dart';

/// ശാന്തം — quiet.
///
/// The most restrained composition: a small block of words sitting in a
/// large room. Centered, sparse, nothing to lean on.
const shanthamSpec = ShareCardSpec(
  lightPaper: Color(0xFFFCFAF4), // AppColors.paper50
  lightInk: Color(0xFF211D17),
  hMargin: 0.145,
  topMargin: 0.130,
  footerSafeArea: 0.090,
  alignment: TextAlign.center,
  verticalPosition: 0.40,
  greetingGapScale: 1.3,
  pauseGapScale: 1.05,
  minPauseGapScale: 0.35,
  lineHeight: 1.58,
  lineHeightMin: 1.40,
  bands: FontSizeBands(
    short: TypeBand(72, 62),
    medium: TypeBand(62, 52),
    long: TypeBand(52, 44),
  ),
);
