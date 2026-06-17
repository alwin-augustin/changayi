import 'package:flutter/material.dart';
import '../../theme/tokens.dart';
import '../../utils/share_utils.dart';
import '../core/aliya_card.dart';
import '../core/aliya_icon.dart';

/// A saved stone (കല്ല്) in the Kallukal collection — the observation in
/// quiet body type with a clay heart and the kept date below. No illustration.
/// Tap the body to read the full observation in a sheet; the small trash glyph
/// removes the stone with an undo snackbar.
class SavedCard extends StatefulWidget {
  final String text;
  final String date;
  final VoidCallback? onDelete;
  final VoidCallback? onTap;

  const SavedCard({
    super.key,
    required this.text,
    required this.date,
    this.onDelete,
    this.onTap,
  });

  @override
  State<SavedCard> createState() => _SavedCardState();
}

class _SavedCardState extends State<SavedCard> {
  final GlobalKey _shareKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).aliya;

    return AliyaCard(
      variant: AliyaCardVariant.raised,
      padding: EdgeInsets.zero,
      onTap: widget.onTap,
      child: Stack(
        children: [
          RepaintBoundary(
            key: _shareKey,
            child: Container(
              color: theme.surface,
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20.0, 18.0, 64.0, 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.text,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: AliyaTypography.body.copyWith(
                      color: theme.text,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 14.0),
                  Row(
                    children: [
                      AliyaIcon(
                        AliyaIconData.heart,
                        size: 14.0,
                        color: theme.accentSoft,
                        fill: true,
                      ),
                      const SizedBox(width: 8.0),
                      Text(
                        widget.date,
                        style: AliyaTypography.caption
                            .copyWith(color: theme.textMuted),
                      ),
                      const Spacer(),
                      Text(
                        '— അളിയാ',
                        style: AliyaTypography.caption
                            .copyWith(color: theme.textFaint),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 8.0,
            right: 8.0,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _GhostTap(
                  onTap: () => ShareUtils.shareWidgetAsImage(_shareKey),
                  child: AliyaIcon(
                    AliyaIconData.share,
                    size: 18.0,
                    color: theme.textFaint,
                  ),
                ),
                if (widget.onDelete != null) ...[
                  const SizedBox(width: 2.0),
                  _GhostTap(
                    onTap: widget.onDelete!,
                    child: AliyaIcon(
                      AliyaIconData.trash,
                      size: 18.0,
                      color: theme.textFaint,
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
