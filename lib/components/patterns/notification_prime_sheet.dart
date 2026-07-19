import 'package:flutter/material.dart';
import 'package:changayi/l10n/app_localizations.dart';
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

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: theme.bg,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.xl),
        ),
        border: Border.all(color: theme.hairline, width: 1.0),
      ),
      padding: const EdgeInsets.fromLTRB(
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
            size: 30.0,
            color: theme.textSecondary,
            seed: 7,
          ),
          const SizedBox(height: 16.0),
          Text(
            l.notifPrimeTitle,
            style: AppTypography.title.copyWith(
              color: theme.text,
              fontSize: 26.0,
            ),
          ),
          const SizedBox(height: 10.0),
          Text(
            l.notifPrimeBody,
            style: AppTypography.hand(
              fontSize: 18.0,
              height: 1.6,
            ).copyWith(color: theme.textSecondary),
          ),
          const SizedBox(height: 24.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              AppButton(
                label: l.notifPrimeDecline,
                variant: AppButtonVariant.ghost,
                size: AppButtonSize.md,
                onPressed: () => Navigator.of(context).pop(false),
              ),
              const SizedBox(width: 10.0),
              AppButton(
                label: l.notifPrimeAccept,
                variant: AppButtonVariant.ink,
                size: AppButtonSize.md,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
