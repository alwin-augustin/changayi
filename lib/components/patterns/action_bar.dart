import 'package:flutter/material.dart';
import 'package:aliya/l10n/app_localizations.dart';
import '../core/aliya_button.dart';
import '../core/aliya_icon_button.dart';
import '../core/aliya_icon.dart';

class ActionBar extends StatelessWidget {
  final VoidCallback onShare;
  final VoidCallback onBookmark;
  final VoidCallback onHeart;
  final bool isBookmarked;
  final bool isHearted;

  const ActionBar({
    super.key,
    required this.onShare,
    required this.onBookmark,
    required this.onHeart,
    this.isBookmarked = false,
    this.isHearted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: AliyaButton(
            label: AppLocalizations.of(context)!.actionShare,
            icon: const AliyaIcon(AliyaIconData.share),
            variant: AliyaButtonVariant.outline,
            size: AliyaButtonSize.md,
            onPressed: onShare,
          ),
        ),
        const SizedBox(width: 12.0),
        AliyaIconButton(
          icon: AliyaIconData.bookmark,
          size: AliyaIconButtonSize.md,
          isActive: isBookmarked,
          onPressed: onBookmark,
        ),
        const SizedBox(width: 12.0),
        AliyaIconButton(
          icon: AliyaIconData.heart,
          size: AliyaIconButtonSize.md,
          isActive: isHearted,
          onPressed: onHeart,
        ),
      ],
    );
  }
}
