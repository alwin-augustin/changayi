import 'package:flutter/material.dart';
import 'package:aliya/l10n/app_localizations.dart';
import '../../theme/tokens.dart';
import '../core/aliya_hand_icon.dart';

/// Two crude, hand-drawn quick actions under the observation: keep (bookmark)
/// and share (send). Ported from the `Action` row in `TodayScreen.jsx`.
class ActionBar extends StatelessWidget {
  final VoidCallback onShare;
  final VoidCallback onBookmark;
  final bool isBookmarked;

  const ActionBar({
    super.key,
    required this.onShare,
    required this.onBookmark,
    this.isBookmarked = false,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _Action(
          icon: AliyaHandIconData.bookmark,
          label: isBookmarked ? l.actionSavedStone : l.actionSaveStone,
          active: isBookmarked,
          fill: isBookmarked,
          onTap: onBookmark,
        ),
        const SizedBox(width: 14.0),
        _Action(
          icon: AliyaHandIconData.send,
          label: l.actionShareStone,
          onTap: onShare,
        ),
      ],
    );
  }
}

class _Action extends StatelessWidget {
  final AliyaHandIconData icon;
  final String label;
  final bool active;
  final bool fill;
  final VoidCallback onTap;

  const _Action({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
    this.fill = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).aliya;
    final color = active ? theme.accent : theme.text;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 4.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AliyaHandIcon(
              icon,
              size: 30.0,
              color: color,
              fill: fill && active,
              seed: active ? 6 : 30,
            ),
            const SizedBox(height: 8.0),
            Text(
              label,
              style: AliyaTypography.caption.copyWith(
                color: active ? theme.accent : theme.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
