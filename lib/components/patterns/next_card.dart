import 'package:flutter/material.dart';
import 'package:aliya/l10n/app_localizations.dart';
import '../../theme/tokens.dart';
import '../core/aliya_card.dart';
import '../core/aliya_icon.dart';

class NextCard extends StatelessWidget {
  const NextCard({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).aliya;

    return AliyaCard(
      variant: AliyaCardVariant.quiet,
      padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          AliyaIcon(AliyaIconData.sunrise, size: 32.0, color: theme.accentSoft, fill: true),
          const SizedBox(height: 16.0),
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                AppLocalizations.of(context)!.actionNext,
                style: AliyaTypography.body.copyWith(
                  color: theme.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
