import 'package:flutter/material.dart';
import '../../theme/tokens.dart';
import '../core/aliya_card.dart';
import '../core/aliya_icon.dart';
import '../../utils/share_utils.dart';

class SavedCard extends StatefulWidget {
  final String text;
  final String date;
  final VoidCallback? onMore;
  final VoidCallback? onTap;

  const SavedCard({
    super.key,
    required this.text,
    required this.date,
    this.onMore,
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
          // Sizing Content
          RepaintBoundary(
            key: _shareKey,
            child: Container(
              color: theme.bg, // Ensure solid background for shared image
              width: double.infinity,
              padding: const EdgeInsets.all(16.0),
              child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.text,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: AliyaTypography.body.copyWith(
                            color: theme.text,
                            height: 1.7,
                          ),
                        ),
                        const SizedBox(height: 16.0),
                        Row(
                          children: [
                            AliyaIcon(AliyaIconData.heart, size: 16.0, color: theme.accentSoft, fill: true),
                            const SizedBox(width: 8.0),
                            Text(
                              widget.date,
                              style: AliyaTypography.caption.copyWith(color: theme.textMuted),
                            ),
                            const Spacer(),
                            Text(
                              '— അളിയാ',
                              style: AliyaTypography.body.copyWith(
                                color: theme.textFaint,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          ),

          // Absolute Action Buttons
          Positioned(
            top: 10.0,
            right: 10.0,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () => ShareUtils.shareWidgetAsImage(_shareKey),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    padding: const EdgeInsets.all(6.0),
                    child: AliyaIcon(
                      AliyaIconData.share,
                      size: 18.0,
                      color: theme.textFaint,
                    ),
                  ),
                ),
                if (widget.onMore != null) ...[
                  const SizedBox(width: 4.0),
                  GestureDetector(
                    onTap: widget.onMore,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: const EdgeInsets.all(6.0),
                      child: AliyaIcon(
                        AliyaIconData.moreVertical,
                        size: 18.0,
                        color: theme.textFaint,
                      ),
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
