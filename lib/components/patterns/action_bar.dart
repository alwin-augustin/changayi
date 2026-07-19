import 'package:flutter/material.dart';
import 'package:changayi/l10n/app_localizations.dart';
import '../../theme/tokens.dart';
import '../core/app_hand_icon.dart';
import '../motion/settle.dart';

/// Two crude, hand-drawn quick actions under the observation: keep (bookmark)
/// and share (send). Ported from the `Action` row in `TodayScreen.jsx`.
///
/// Saving doesn't animate the bookmark — the label quietly settles from
/// സൂക്ഷിക്കൂ to സൂക്ഷിച്ചു and the glyph fills. The moment itself belongs
/// to the stone drifting into the cairn (see stone_drift.dart).
class ActionBar extends StatelessWidget {
  final VoidCallback onShare;
  final VoidCallback onBookmark;
  final bool isBookmarked;

  /// Anchors the bookmark glyph so the save-a-stone drift can start
  /// from it.
  final GlobalKey? bookmarkKey;

  const ActionBar({
    super.key,
    required this.onShare,
    required this.onBookmark,
    this.isBookmarked = false,
    this.bookmarkKey,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _Action(
          icon: AppHandIconData.bookmark,
          iconKey: bookmarkKey,
          label: isBookmarked ? l.actionSavedStone : l.actionSaveStone,
          active: isBookmarked,
          fill: isBookmarked,
          onTap: onBookmark,
        ),
        const SizedBox(width: 14.0),
        _Action(
          icon: AppHandIconData.send,
          label: l.actionShareStone,
          onTap: onShare,
        ),
      ],
    );
  }
}

class _Action extends StatelessWidget {
  final AppHandIconData icon;
  final String label;
  final bool active;
  final bool fill;
  final VoidCallback onTap;
  final GlobalKey? iconKey;

  const _Action({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
    this.fill = false,
    this.iconKey,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    final color = active ? theme.accent : theme.text;

    Widget glyph = AppHandIcon(
      icon,
      size: 30.0,
      color: color,
      fill: fill && active,
      // The wobble seed is held constant across states — changing it would
      // redraw the glyph as a different hand-drawn shape, a visible pop.
      seed: 6,
    );
    if (iconKey != null) {
      glyph = KeyedSubtree(key: iconKey, child: glyph);
    }

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 4.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            glyph,
            const SizedBox(height: 8.0),
            // Settle — the label quietly becomes the saved state.
            Settle<String>(
              value: label,
              alignment: Alignment.center,
              child: Text(
                label,
                style: AppTypography.caption.copyWith(
                  color: active ? theme.accent : theme.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
