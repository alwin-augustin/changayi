import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:changayi/l10n/app_localizations.dart';
import '../../theme/layout_tokens.dart';
import '../../theme/tokens.dart';
import '../core/app_button.dart';
import '../core/app_hand_icon.dart';
import '../motion/paper_sheet.dart';

/// Primes for notification permission before the OS dialog ever appears.
/// Returns true for "വേണം", false for "ഇപ്പോൾ വേണ്ട", null when the
/// barrier dismissed the sheet (treated as neither — ask again next launch).
Future<bool?> showNotificationPrimeSheet(BuildContext context) {
  return showPaperSheet<bool>(
    context: context,
    builder: (sheetContext) => const _NotificationPrimeSheet(),
  );
}

class _NotificationPrimeSheet extends StatelessWidget {
  const _NotificationPrimeSheet();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    final l = AppLocalizations.of(context)!;
    final size = MediaQuery.sizeOf(context);
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final isWide = size.width >= 600.0;
    final compactHeight =
        AppLayout.isCompactHeight(size.height, textScale: textScale);

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: compactHeight
            ? math.max(size.height * 0.85, size.height - 24.0)
            : size.height * (isWide ? 0.85 : 0.9),
        maxWidth: isWide ? 480.0 : double.infinity,
      ),
      child: Container(
        width: isWide ? 480.0 : double.infinity,
        decoration: BoxDecoration(
          color: theme.bg,
          borderRadius: isWide
              ? BorderRadius.circular(AppRadius.xl)
              : const BorderRadius.vertical(
                  top: Radius.circular(AppRadius.xl),
                ),
          border: Border.all(color: theme.hairline, width: 1.0),
          boxShadow: isWide ? AppShadows.card : null,
        ),
        child: SingleChildScrollView(
          padding: compactHeight
              ? const EdgeInsets.fromLTRB(18.0, 16.0, 18.0, 16.0)
              : const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  28.0,
                  AppSpacing.gutter,
                  AppSpacing.s7,
                ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppHandIcon(
                AppHandIconData.sprout,
                size: compactHeight ? 24.0 : 30.0,
                color: theme.textSecondary,
                seed: 7,
              ),
              SizedBox(height: compactHeight ? 10.0 : 16.0),
              Semantics(
                header: true,
                child: Text(
                  l.notifPrimeTitle,
                  style: AppTypography.title.copyWith(
                    color: theme.text,
                    fontSize: 26.0,
                  ),
                ),
              ),
              SizedBox(height: compactHeight ? 6.0 : 10.0),
              Text(
                l.notifPrimeBody,
                style: AppTypography.hand(
                  fontSize: 18.0,
                  height: 1.6,
                ).copyWith(color: theme.textSecondary),
              ),
              SizedBox(height: compactHeight ? 12.0 : 24.0),
              Align(
                alignment: Alignment.centerRight,
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 10.0,
                  runSpacing: 8.0,
                  children: [
                    AppButton(
                      label: l.notifPrimeDecline,
                      variant: AppButtonVariant.ghost,
                      size: AppButtonSize.md,
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                    AppButton(
                      label: l.notifPrimeAccept,
                      variant: AppButtonVariant.ink,
                      size: AppButtonSize.md,
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
