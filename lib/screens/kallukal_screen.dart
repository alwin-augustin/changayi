import 'package:flutter/material.dart';
import '../../theme/tokens.dart';
import 'package:aliya/l10n/app_localizations.dart';
import '../components/core/aliya_card.dart';
import '../components/core/aliya_icon.dart';
import '../components/patterns/saved_card.dart';
import '../state/app_state.dart';

class KallukalScreen extends StatelessWidget {
  const KallukalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).aliya;
    final appState = AppStateProvider.of(context);
    final saved = appState.savedStones;

    return ListView(
      padding: const EdgeInsets.fromLTRB(24.0, 8.0, 24.0, 28.0),
      children: [
        // Header
        Text(
          AppLocalizations.of(context)!.stonesTitle,
          style: AliyaTypography.title.copyWith(color: theme.text),
        ),
        const SizedBox(height: 4.0),
        Text(
          AppLocalizations.of(context)!.stonesSubtitle,
          style: AliyaTypography.body.copyWith(color: theme.textSecondary),
        ),
        const SizedBox(height: AliyaSpacing.sectionGap),

        AliyaCard(
          variant: AliyaCardVariant.quiet,
          padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  AliyaIcon(AliyaIconData.stones, size: 30.0, color: theme.accentSoft, fill: true),
                  const SizedBox(width: 12.0),
                  Text(
                    '${saved.length}',
                    style: AliyaTypography.display.copyWith(color: theme.text, fontSize: 36.0, height: 1.0),
                  ),
                  const SizedBox(width: 8.0),
                  Text(
                    'കല്ലുകൾ',
                    style: AliyaTypography.body.copyWith(color: theme.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 12.0),
              Text(
                AppLocalizations.of(context)!.stonesCountSuffix,
                style: AliyaTypography.caption.copyWith(color: theme.textMuted),
              ),
            ],
          ),
        ),
        const SizedBox(height: AliyaSpacing.sectionGap),

        // List
        ...saved.map((s) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 14.0),
            child: SavedCard(
              text: s.text,
              date: s.date,
              onMore: () => appState.removeSavedStone(s.id),
            ),
          );
        }),

        if (saved.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40.0, horizontal: 20.0),
            child: Text(
              AppLocalizations.of(context)!.stonesEmptyState,
              textAlign: TextAlign.center,
              style: AliyaTypography.body.copyWith(
                color: theme.textMuted,
                height: 1.7,
              ),
            ),
          ),

        const SizedBox(height: 6.0),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AliyaIcon(AliyaIconData.stones, size: 18.0, color: theme.textFaint, fill: true),
            const SizedBox(width: 10.0),
            Text(
              AppLocalizations.of(context)!.stonesFooterText,
              textAlign: TextAlign.center,
              style: AliyaTypography.caption.copyWith(
                color: theme.textMuted,
                height: 1.7,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
