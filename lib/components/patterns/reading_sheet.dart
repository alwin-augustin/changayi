import 'package:flutter/material.dart';
import 'package:aliya/l10n/app_localizations.dart';
import '../../theme/tokens.dart';
import '../core/aliya_icon.dart';
import '../core/aliya_icon_button.dart';

/// A full-bleed modal sheet for reading something at hero scale — a saved
/// stone or a kept note. Calm chrome: a drag handle, a top action row (close
/// + secondary actions like share/delete), then the content. No illustrations.
///
/// Use [showReadingSheet] to open. Returns when the sheet is dismissed.
Future<void> showReadingSheet({
  required BuildContext context,
  required Widget child,
  VoidCallback? onShare,
  VoidCallback? onDelete,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Theme.of(context).aliya.scrim,
    useSafeArea: true,
    builder: (sheetContext) => _ReadingSheet(
      onShare: onShare,
      onDelete: onDelete,
      child: child,
    ),
  );
}

class _ReadingSheet extends StatelessWidget {
  final Widget child;
  final VoidCallback? onShare;
  final VoidCallback? onDelete;

  const _ReadingSheet({
    required this.child,
    this.onShare,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).aliya;
    final l = AppLocalizations.of(context)!;
    final size = MediaQuery.of(context).size;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: size.height * 0.9),
      child: Container(
        decoration: BoxDecoration(
          color: theme.bg,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AliyaRadius.xl),
          ),
          border: Border.all(color: theme.hairline, width: 1.0),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Padding(
              padding: const EdgeInsets.only(top: 10.0, bottom: 6.0),
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            // Action row
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AliyaSpacing.gutterTight,
                4.0,
                AliyaSpacing.gutterTight,
                4.0,
              ),
              child: Row(
                children: [
                  AliyaIconButton(
                    icon: AliyaIconData.x,
                    size: AliyaIconButtonSize.sm,
                    variant: AliyaIconButtonVariant.ghost,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const Spacer(),
                  if (onShare != null)
                    AliyaIconButton(
                      icon: AliyaIconData.share,
                      size: AliyaIconButtonSize.sm,
                      variant: AliyaIconButtonVariant.ghost,
                      onPressed: () {
                        Navigator.of(context).maybePop();
                        onShare!();
                      },
                    ),
                  if (onShare != null && onDelete != null)
                    const SizedBox(width: 4.0),
                  if (onDelete != null)
                    AliyaIconButton(
                      icon: AliyaIconData.trash,
                      size: AliyaIconButtonSize.sm,
                      variant: AliyaIconButtonVariant.ghost,
                      onPressed: () {
                        Navigator.of(context).maybePop();
                        onDelete!();
                      },
                    ),
                ],
              ),
            ),
            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AliyaSpacing.gutter,
                  12.0,
                  AliyaSpacing.gutter,
                  AliyaSpacing.s7,
                ),
                child: child,
              ),
            ),
            // Hint: close label for accessibility/discoverability
            Semantics(
              label: l.actionClose,
              container: true,
              child: const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}
