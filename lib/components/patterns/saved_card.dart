import 'package:flutter/material.dart';
import '../../theme/tokens.dart';
import '../../utils/ml_date.dart';
import '../../utils/share_utils.dart';
import '../core/app_card.dart';
import '../core/app_hand_icon.dart';
import '../core/app_icon.dart';
import 'handwritten_text.dart';
import 'share_card.dart';

/// A saved stone (കല്ല്) in the Kallukal collection — the observation in
/// quiet body type with a clay heart below. No illustration.
/// Tap the body to read the full observation in a sheet; the small trash glyph
/// removes the stone with an undo margin note.
class SavedCard extends StatelessWidget {
  final String text;

  /// Raw kept-date and a stable seed, used to compose the branded torn-slip
  /// share image. Falls back to now/[text] when not supplied.
  final DateTime? shareDate;
  final Object? shareSeed;

  final VoidCallback? onDelete;
  final VoidCallback? onTap;

  const SavedCard({
    super.key,
    required this.text,
    this.shareDate,
    this.shareSeed,
    this.onDelete,
    this.onTap,
  });

  /// The branded ShareCard is built off-screen only for the moment of
  /// capture — mounting one per list card would rasterise thousands of
  /// grain speckles for images nobody is looking at.
  void _share(BuildContext context) {
    ShareUtils.shareBuiltWidget(
      context,
      ShareCard(
        text: text,
        date: shareDate ?? DateTime.now(),
        seed: shareSeed ?? text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;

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
              // Right inset clears the share/delete glyphs overlaid top-right.
              padding: const EdgeInsets.fromLTRB(20.0, 18.0, 92.0, 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Same hand as the expanded reading sheet
                  // (_StoneSheetContent) — the card is a preview of that page.
                  HandwrittenText(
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
                  const SizedBox(height: 14.0),
                  Row(
                    children: [
                      AppIcon(
                        AppIconData.heart,
                        size: 14.0,
                        color: theme.accentSoft,
                        fill: true,
                      ),
                      if (shareDate != null) ...[
                        const SizedBox(width: 10.0),
                        Text(
                          formatMlDate(shareDate!),
                          style: AppTypography.caption
                              .copyWith(color: theme.textFaint),
                        ),
                      ],
                      const Spacer(),
                      Text(
                        '— ചങ്ങായി',
                        style: AppTypography.caption
                            .copyWith(color: theme.textFaint),
                      ),
                    ],
                  ),
                ],
              ),
          ),
          Positioned(
            top: 8.0,
            right: 8.0,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _GhostTap(
                  onTap: () => _share(context),
                  child: AppHandIcon(
                    AppHandIconData.share,
                    size: 18.0,
                    color: theme.textFaint,
                    rough: 1.1,
                    seed: 57,
                  ),
                ),
                if (onDelete != null) ...[
                  const SizedBox(width: 2.0),
                  _GhostTap(
                    onTap: onDelete!,
                    child: AppHandIcon(
                      AppHandIconData.trash,
                      size: 18.0,
                      color: theme.textFaint,
                      rough: 1.1,
                      seed: 57,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GhostTap extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  const _GhostTap({required this.child, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: child,
      ),
    );
  }
}
