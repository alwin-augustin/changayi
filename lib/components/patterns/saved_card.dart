import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../theme/tokens.dart';
import '../../utils/share_utils.dart';
import '../core/app_card.dart';
import '../core/app_icon.dart';
import 'share_card.dart';

/// A saved stone (കല്ല്) in the Kallukal collection — the observation in
/// quiet body type with a clay heart below. No illustration.
/// Tap the body to read the full observation in a sheet; the small trash glyph
/// removes the stone with an undo margin note.
class SavedCard extends StatefulWidget {
  final String text;

  /// Raw kept-date and a stable seed, used to compose the branded 9:16 share
  /// image. Falls back to now/[text] when not supplied.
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

  @override
  State<SavedCard> createState() => _SavedCardState();
}

class _SavedCardState extends State<SavedCard> {
  final GlobalKey _shareKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;

    return AppCard(
      variant: AppCardVariant.raised,
      padding: EdgeInsets.zero,
      onTap: widget.onTap,
      child: Stack(
        children: [
          // Off-screen branded card captured when sharing — see ShareCard.
          Positioned(
            left: -10000.0,
            top: 0.0,
            child: RepaintBoundary(
              key: _shareKey,
              child: ShareCard(
                text: widget.text,
                date: widget.shareDate ?? DateTime.now(),
                seed: widget.shareSeed ?? widget.text,
              ),
            ),
          ),
          Container(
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
                    style: AppTypography.body.copyWith(
                      color: theme.text,
                      height: 1.6,
                    ),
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
                      if (widget.shareDate != null) ...[
                        const SizedBox(width: 10.0),
                        Text(
                          DateFormat('d MMM yyyy').format(widget.shareDate!),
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
                  onTap: () => ShareUtils.shareWidgetAsImage(_shareKey),
                  child: AppIcon(
                    AppIconData.share,
                    size: 18.0,
                    color: theme.textFaint,
                  ),
                ),
                if (widget.onDelete != null) ...[
                  const SizedBox(width: 2.0),
                  _GhostTap(
                    onTap: widget.onDelete!,
                    child: AppIcon(
                      AppIconData.trash,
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
