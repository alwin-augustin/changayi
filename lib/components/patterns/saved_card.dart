import 'package:flutter/material.dart';
import 'package:changayi/l10n/app_localizations.dart';
import '../../models/observation.dart';
import '../../state/app_state.dart';
import '../../theme/tokens.dart';
import '../../utils/ml_date.dart';
import '../core/app_card.dart';
import '../core/app_hand_icon.dart';
import '../core/app_icon.dart';
import 'handwritten_text.dart';
import 'share_sheet.dart';

/// A saved stone (കല്ല്) in the Kallukal collection — the observation in
/// quiet body type with a clay heart below. No illustration.
/// Tap the body to read the full observation in a sheet; the small trash glyph
/// removes the stone with an undo margin note.
class SavedCard extends StatelessWidget {
  final Observation observation;

  /// The date the stone was kept, shown on this card only. It is deliberately
  /// not carried onto the shared slip: a stone saved in March, shared in
  /// August, would print whichever date happened to be at hand.
  final DateTime? shareDate;

  /// Stable seed for this card's hand — its border, its writing and the grain
  /// of its shared slip. Falls back to the observation text.
  final Object? shareSeed;

  final VoidCallback? onDelete;
  final VoidCallback? onTap;

  const SavedCard({
    super.key,
    required this.observation,
    this.shareDate,
    this.shareSeed,
    this.onDelete,
    this.onTap,
  });

  String get text => observation.content;

  /// The share sheet previews the card and captures it only when the reader
  /// commits — mounting a ShareCardView per list card would rasterise
  /// thousands of grain speckles for images nobody is looking at.
  void _share(BuildContext context) {
    final analytics = AppStateProvider.of(context).analytics;
    analytics.shareStarted(
      category: observation.category,
      date: observation.publishDate.isNotEmpty
          ? observation.publishDate
          : observation.id,
    );
    showShareSheet(
      context: context,
      observation: observation,
      seed: shareSeed ?? text,
      analytics: analytics,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    final l = AppLocalizations.of(context);

    return AppCard(
      variant: AppCardVariant.raised,
      padding: EdgeInsets.zero,
      onTap: onTap,
      // Same seed as the handwriting, so this card's border is its own.
      seed: shareSeed ?? text,
      child: Stack(
        children: [
          // No fill of its own — the AppCard's hand-drawn shape is the paper;
          // a square colour here would poke past the wobbled corners.
          Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20.0, 18.0, 20.0, 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top text clears the share/delete glyphs overlaid top-right,
                  // while the footer row spans the full card width.
                  Padding(
                    padding: const EdgeInsets.only(right: 84.0),
                    child: HandwrittenText(
                      text: text,
                      seed: shareSeed ?? text,
                      rotate: false,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.hand(
                        fontSize: 17.0,
                        height: 1.6,
                      ).copyWith(color: theme.text),
                    ),
                  ),
                  const SizedBox(height: 14.0),
                  Row(
                    children: [
                      AppIcon(
                        AppIconData.heart,
                        size: 14.0,
                        color: theme.accent,
                        fill: true,
                      ),
                      if (shareDate != null) ...[
                        const SizedBox(width: 10.0),
                        Expanded(
                          child: Text(
                            formatMlDate(shareDate!),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption
                                .copyWith(color: theme.textMuted),
                          ),
                        ),
                      ] else
                        const Spacer(),
                      const SizedBox(width: 8.0),
                      Text(
                        '— ചങ്ങായി',
                        style: AppTypography.caption
                            .copyWith(color: theme.textMuted),
                      ),
                    ],
                  ),
                ],
              ),
          ),
          Positioned(
            top: 4.0,
            right: 4.0,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _GhostTap(
                  label: l?.actionShareStone ?? 'പങ്കിടുക',
                  onTap: () => _share(context),
                  child: AppHandIcon(
                    AppHandIconData.share,
                    size: 18.0,
                    color: theme.textSecondary,
                    rough: 1.1,
                    seed: 57,
                  ),
                ),
                if (onDelete != null)
                  _GhostTap(
                    label: l?.actionDelete ?? 'നീക്കം ചെയ്യുക',
                    onTap: onDelete!,
                    child: AppHandIcon(
                      AppHandIconData.trash,
                      size: 18.0,
                      color: theme.textSecondary,
                      rough: 1.1,
                      seed: 57,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GhostTap extends StatelessWidget {
  final String label;
  final Widget child;
  final VoidCallback onTap;
  const _GhostTap({
    required this.label,
    required this.child,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 44.0, minHeight: 44.0),
          child: Center(child: child),
        ),
      ),
    );
  }
}
