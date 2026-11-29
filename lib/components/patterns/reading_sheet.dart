import 'package:flutter/material.dart';
import 'package:changayi/l10n/app_localizations.dart';
import '../../theme/tokens.dart';
import '../core/app_button.dart';
import '../core/app_hand_icon.dart';
import '../core/app_icon_button.dart';
import '../motion/paper_sheet.dart';

/// A full-bleed modal sheet for reading something at hero scale — a saved
/// stone or a kept note. Calm chrome: a top action row (close + secondary
/// actions like edit/share/delete), then the content. No illustrations.
///
/// Opens with the Lift verb — the page rises 8dp and fades in; barrier tap
/// or the close action puts it down. Not draggable.
///
/// Use [showReadingSheet] to open. Returns when the sheet is dismissed.
Future<void> showReadingSheet({
  required BuildContext context,
  required Widget child,
  VoidCallback? onShare,
  VoidCallback? onEdit,
  VoidCallback? onDelete,
}) {
  return showPaperSheet<void>(
    context: context,
    builder: (sheetContext) => _ReadingSheet(
      onShare: onShare,
      onEdit: onEdit,
      onDelete: onDelete,
      child: child,
    ),
  );
}

class _ReadingSheet extends StatelessWidget {
  final Widget child;
  final VoidCallback? onShare;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _ReadingSheet({
    required this.child,
    this.onShare,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    final l = AppLocalizations.of(context)!;
    final size = MediaQuery.sizeOf(context);

    final isTablet = size.width >= 600.0;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: size.height * (isTablet ? 0.85 : 0.9),
        maxWidth: isTablet ? 580.0 : double.infinity,
      ),
      child: Container(
        width: isTablet ? 580.0 : double.infinity,
        decoration: BoxDecoration(
          color: theme.bg,
          borderRadius: isTablet
              ? BorderRadius.circular(AppRadius.xl)
              : const BorderRadius.vertical(
                  top: Radius.circular(AppRadius.xl),
                ),
          border: Border.all(color: theme.hairline, width: 1.0),
          boxShadow: isTablet ? AppShadows.card : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Action row. No drag handle — the sheet lifts and settles;
            // it is not draggable.
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutterTight,
                10.0,
                AppSpacing.gutterTight,
                4.0,
              ),
              child: Row(
                children: [
                  Semantics(
                    button: true,
                    label: l.actionClose,
                    child: AppIconButton(
                      handIcon: AppHandIconData.x,
                      size: AppIconButtonSize.sm,
                      variant: AppIconButtonVariant.ghost,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  ),
                  const Spacer(),
                  if (onEdit != null)
                    AppButton(
                      label: l.actionEdit,
                      variant: AppButtonVariant.ghost,
                      size: AppButtonSize.sm,
                      onPressed: () {
                        Navigator.of(context).maybePop();
                        onEdit!();
                      },
                    ),
                  if (onShare != null)
                    Semantics(
                      button: true,
                      label: l.actionShareStone,
                      child: AppIconButton(
                        handIcon: AppHandIconData.share,
                        size: AppIconButtonSize.sm,
                        variant: AppIconButtonVariant.ghost,
                        onPressed: () {
                          Navigator.of(context).maybePop();
                          onShare!();
                        },
                      ),
                    ),
                  if ((onShare != null || onEdit != null) && onDelete != null)
                    const SizedBox(width: 2.0),
                  if (onDelete != null)
                    Semantics(
                      button: true,
                      label: l.actionDelete,
                      child: AppIconButton(
                        handIcon: AppHandIconData.trash,
                        size: AppIconButtonSize.sm,
                        variant: AppIconButtonVariant.ghost,
                        onPressed: () {
                          Navigator.of(context).maybePop();
                          onDelete!();
                        },
                      ),
                    ),
                ],
              ),
            ),
            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  12.0,
                  AppSpacing.gutter,
                  AppSpacing.s7,
                ),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
