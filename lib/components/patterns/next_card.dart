import 'package:flutter/material.dart';
import 'package:aliya/l10n/app_localizations.dart';
import '../../theme/tokens.dart';
import '../core/aliya_card.dart';
import '../core/aliya_icon.dart';

/// Tomorrow's promise — the gentle close of the Today screen.
/// A clay sunrise, a centred title, a quiet subtitle. No actions.
class NextCard extends StatelessWidget {
  const NextCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).aliya;
    final l = AppLocalizations.of(context)!;

    return AliyaCard(
      variant: AliyaCardVariant.quiet,
      padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          AliyaIcon(
            AliyaIconData.sunrise,
            size: 28.0,
            color: theme.accent,
            fill: false,
          ),
          const SizedBox(height: 12.0),
          Text(
            l.actionNext,
            textAlign: TextAlign.center,
            style: AliyaTypography.body.copyWith(
              color: theme.text,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
