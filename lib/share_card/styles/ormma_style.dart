import 'package:flutter/painting.dart';

import '../domain/share_card_spec.dart';

/// ഓർമ്മ — a remembered page.
///
/// The warmest paper and a softer ink: a page kept long enough that its
/// contrast has mellowed. Slower rhythm, intimate margins. No aging
/// effects — time is suggested by tone alone.
const ormmaSpec = ShareCardSpec(
  lightPaper: Color(0xFFE9E1D2), // AppColors.paper300
  lightInk: Color(0xFF423C32), // AppColors.ink700 — dried, softened ink
  hMargin: 0.120,
  topMargin: 0.105,
  footerSafeArea: 0.085,
  alignment: TextAlign.left,
  verticalPosition: 0.44,
  greetingGapScale: 1.5,
  pauseGapScale: 0.95,
  minPauseGapScale: 0.32,
  lineHeight: 1.55,
  lineHeightMin: 1.40,
  bands: FontSizeBands(
    short: TypeBand(72, 62),
    medium: TypeBand(61, 51),
    long: TypeBand(51, 44),
  ),
);
