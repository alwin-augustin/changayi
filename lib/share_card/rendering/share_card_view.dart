import 'package:flutter/material.dart';

import '../../components/core/changayi_logo.dart';
import '../../composition/motifs.dart';
import '../../models/observation.dart';
import '../../theme/tokens.dart';
import '../domain/share_card_format.dart';
import '../domain/share_card_style.dart';
import '../styles/share_card_styles.dart';
import 'observation_layout.dart';
import 'paper_painter.dart';
import 'text_fitter.dart';

/// A Changayi share card: one observation, handwritten on warm paper.
///
/// The same widget renders the share-sheet preview and the exported PNG —
/// laid out in output pixels and scaled by a FittedBox for preview, so what
/// is previewed is exactly what is shared.
///
/// Determinism: the same (observation, style, format, surface) always paints
/// identical pixels. Type carries no daily hand-drift — a shared card must
/// reproduce forever.
class ShareCardView extends StatelessWidget {
  final Observation observation;
  final ShareCardStyle style;
  final ShareCardFormat format;
  final ShareCardSurface surface;

  const ShareCardView({
    super.key,
    required this.observation,
    this.style = ShareCardStyle.thaal,
    this.format = ShareCardFormat.portrait4x5,
    this.surface = ShareCardSurface.light,
  });

  @override
  Widget build(BuildContext context) {
    final spec = specFor(style);
    final palette = spec.paletteFor(surface);
    final fitted = fitShareCard(
      content: observation.content,
      spec: spec,
      format: format,
    );

    final layout = EditorialLayout.parse(observation.content);
    final hMargin = spec.hMargin.pxOf(format.width);
    // The mark rests in the upper half of its reserved strip — anchored,
    // never crowded against the canvas edge.
    final logoBottom = spec.footerSafeArea.pxOf(format.height) * 0.55;
    final motif = resolveMotifFor(
      tags: observation.tags,
      content: observation.content,
      category: observation.category,
      explicitMotif: observation.presentation.motif,
    );
    final showMotif = motif != null &&
        !fitted.overflowed &&
        fitted.spaceBelow >= 200.0;

    return SizedBox(
      width: format.width,
      height: format.height,
      // Self-contained material context so the hand never picks up the
      // framework's yellow test-decoration when mounted bare.
      child: Material(
        type: MaterialType.transparency,
        child: CustomPaint(
          painter: PaperPainter(
            paper: palette.paper,
            ink: palette.ink,
            seed: observation.id.hashCode,
          ),
          child: Stack(
            children: [
              if (layout.groups.isNotEmpty)
                Positioned.fill(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: hMargin + fitted.groupOffsets.first.dx,
                      right: hMargin,
                      top: fitted.blockTop,
                    ),
                    child: Column(
                      crossAxisAlignment: _crossAxisAlignmentFor(
                        spec.alignment,
                      ),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < layout.groups.length; i++) ...[
                          if (i > 0) SizedBox(height: fitted.gaps[i - 1]),
                          Transform.translate(
                            offset: fitted.groupOffsets[i],
                            child: Text(
                              layout.groups[i].text,
                              textAlign: spec.alignment,
                              textScaler: TextScaler.noScaling,
                              style: TextStyle(
                                fontFamily: AppTypography.fontHand,
                                fontSize: fitted.fontSize,
                                height: fitted.lineHeight,
                                color: palette.ink,
                              ),
                            ),
                          ),
                        ],
                        if (showMotif)
                          Padding(
                            padding: EdgeInsets.only(
                              top: 36.0 + fitted.extraBottomShift,
                            ),
                            child: ObservationMotifWidget(
                              motif: motif,
                              variation: observation.id.hashCode.abs() % 8,
                              color: palette.ink,
                              width: 216.0,
                              height: 148.0,
                              opacity: 0.72,
                              strokeWidth: 1.8,
                              animate: false,
                              revealed: true,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
            Positioned(
              right: hMargin,
              bottom: logoBottom,
              child: ChangayiLogo(
                size: spec.logoSize,
                color: surface == ShareCardSurface.dark
                    ? ChangayiLogoColor.light
                    : ChangayiLogoColor.green,
                // The pale stone must not depend on the ambient theme — the
                // card carries its own ink so exports are deterministic.
                tintOverride: surface == ShareCardSurface.dark
                    ? palette.ink.withValues(alpha: 0.82)
                    : null,
              ),
            ),
            ],
          ),
        ),
      ),
    );
  }
}

CrossAxisAlignment _crossAxisAlignmentFor(TextAlign alignment) =>
    switch (alignment) {
      TextAlign.center => CrossAxisAlignment.center,
      _ => CrossAxisAlignment.start,
    };
