import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:app/l10n/app_localizations.dart';
import '../../theme/tokens.dart';
import '../components/core/app_hand_icon.dart';
import '../components/patterns/handwritten_text.dart';
import '../components/patterns/hand_underline.dart';
import '../components/patterns/torn_divider.dart';
import '../components/patterns/action_bar.dart';
import '../components/patterns/share_card.dart';
import '../state/app_state.dart';
import '../utils/share_utils.dart';

class TodayScreen extends StatefulWidget {
  final VoidCallback onSettings;

  const TodayScreen({super.key, required this.onSettings});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  final GlobalKey _shareKey = GlobalKey();

  DateTime _observationDate(String publishDate) {
    return DateTime.tryParse(publishDate) ?? DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    final l = AppLocalizations.of(context)!;
    final appState = AppStateProvider.of(context);

    if (appState.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
          child: Text(
            appState.errorMessage!,
            textAlign: TextAlign.center,
            style: AppTypography.body.copyWith(color: theme.textSecondary),
          ),
        ),
      );
    }

    if (appState.isLoading) {
      return Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            color: theme.accent,
            strokeWidth: 1.75,
          ),
        ),
      );
    }

    final observation = appState.currentObservation;
    if (observation == null) return const SizedBox();

    final date = _observationDate(observation.publishDate);
    final saved = appState.isCurrentSaved;

    return Stack(
      children: [
        // The share card lives in the tree (so it inherits Theme, Localizations
        // and Directionality) but is parked far off-screen. Capturing its
        // RepaintBoundary yields a branded 9:16 image regardless of what is
        // currently visible. Off-screen — not Offstage — so it still paints and
        // toImage() is never blank.
        Positioned(
          left: -10000.0,
          top: 0.0,
          child: RepaintBoundary(
            key: _shareKey,
            child: ShareCard(
              text: observation.content,
              date: date,
              seed: observation.date,
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  10.0,
                  AppSpacing.gutter,
                  0,
                ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hand-lettered head: wordmark + wobbly underline.
                Text(
                  l.appWordmark,
                  style: AppTypography.wordmark.copyWith(
                    color: theme.text,
                    fontSize: 30.0,
                  ),
                ),
                const SizedBox(height: 2.0),
                Padding(
                  padding: const EdgeInsets.only(left: 2.0),
                  child: HandUnderline(width: 86.0, color: theme.text),
                ),
                const SizedBox(height: 22.0),

                // Editorial date column.
                _DateColumn(date: date),
                const SizedBox(height: 30.0),

                // The observation — Chilanka, generous. Shrinks to fit the
                // available height so longer observations are never clipped.
                Expanded(
                  child: Container(
                    alignment: Alignment.centerLeft,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppSpacing.readable,
                        ),
                        child: HandwrittenText(
                          text: observation.content,
                          seed: observation.date,
                          style: AppTypography.hero.copyWith(
                            color: theme.text,
                            fontSize: 32.0,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12.0),
                ActionBar(
                  onShare: () => ShareUtils.shareWidgetAsImage(_shareKey),
                  onBookmark: appState.toggleSave,
                  isBookmarked: saved,
                ),
                    const SizedBox(height: 18.0),
                  ],
                ),
              ),
            ),

            // Torn-paper shelf holding today's stone.
            TornDivider(height: 26.0, band: theme.surfaceQuiet),
            Container(
              color: theme.surfaceQuiet,
              padding: const EdgeInsets.fromLTRB(22.0, 6.0, 22.0, 22.0),
              child: _StoneShelf(saved: saved),
            ),
          ],
        ),
      ],
    );
  }
}

class _DateColumn extends StatelessWidget {
  final DateTime date;
  const _DateColumn({required this.date});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          DateFormat('MMM').format(date).toUpperCase(),
          style: AppTypography.caption.copyWith(
            color: theme.textMuted,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 2.0),
        Text(
          DateFormat('d').format(date),
          style: AppTypography.display.copyWith(
            color: theme.text,
            fontSize: 40.0,
            height: 1.0,
          ),
        ),
        const SizedBox(height: 2.0),
        Text(
          DateFormat('EEE').format(date),
          style: AppTypography.caption.copyWith(
            color: theme.textMuted,
            letterSpacing: 0.6,
          ),
        ),
      ],
    );
  }
}

class _StoneShelf extends StatelessWidget {
  final bool saved;
  const _StoneShelf({required this.saved});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    final l = AppLocalizations.of(context)!;

    return Container(
      decoration: BoxDecoration(
        color: theme.surface,
        border: Border.all(color: theme.border, width: 1.0),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.soft,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
      child: Row(
        children: [
          AppHandIcon(
            AppHandIconData.cairn,
            size: 34.0,
            color: theme.textSecondary,
            seed: saved ? 12 : 40,
          ),
          const SizedBox(width: 14.0),
          Expanded(
            child: Text(
              saved ? l.todayShelfSaved : l.todayShelfUnsaved,
              style: AppTypography.label.copyWith(
                color: theme.textSecondary,
                height: 1.4,
              ),
            ),
          ),
          if (saved) ...[
            const SizedBox(width: 12.0),
            AppHandIcon(
              AppHandIconData.dot,
              size: 12.0,
              color: theme.accent,
              fill: true,
            ),
          ],
        ],
      ),
    );
  }
}
