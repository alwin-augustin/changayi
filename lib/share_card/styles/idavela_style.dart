import 'package:flutter/painting.dart';

import '../domain/share_card_spec.dart';

/// ഇടവേള — pause.
///
/// Whitespace is the composition. The observation occupies a deliberately
/// small share of the canvas and the emptiness is left alone: it is the
/// point, not an oversight.
const idavelaSpec = ShareCardSpec(
  lightPaper: Color(0xFFFCFAF4), // AppColors.paper50
  lightInk: Color(0xFF211D17),
  hMargin: 0.150,
  topMargin: 0.160,
  footerSafeArea: 0.100,
  alignment: TextAlign.center,
  verticalPosition: 0.34,
  greetingGapScale: 1.3,
  pauseGapScale: 1.15,
  minPauseGapScale: 0.40,
  lineHeight: 1.60,
  lineHeightMin: 1.42,
  bands: FontSizeBands(
    short: TypeBand(68, 58),
    medium: TypeBand(58, 48),
    long: TypeBand(48, 42),
  ),
);
