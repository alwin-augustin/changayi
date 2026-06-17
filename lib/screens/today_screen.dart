import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:aliya/l10n/app_localizations.dart';
import '../../theme/tokens.dart';
import '../components/core/aliya_hand_icon.dart';
import '../components/patterns/handwritten_text.dart';
import '../components/patterns/hand_underline.dart';
import '../components/patterns/torn_divider.dart';
import '../components/patterns/action_bar.dart';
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
    final theme = Theme.of(context).aliya;
    final l = AppLocalizations.of(context)!;
    final appState = AppStateProvider.of(context);

    if (appState.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AliyaSpacing.gutter),
          child: Text(
            appState.errorMessage!,
            textAlign: TextAlign.center,
            style: AliyaTypography.body.copyWith(color: theme.textSecondary),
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AliyaSpacing.gutter,
              10.0,
              AliyaSpacing.gutter,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hand-lettered head: wordmark + wobbly underline.
                Text(
                  l.appWordmark,
                  style: AliyaTypography.wordmark.copyWith(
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

                // The observation — Chilanka, generous, captured for share.
                // Shrinks to fit the available height so longer observations
                // are never clipped.
                Expanded(
                  child: RepaintBoundary(
                    key: _shareKey,
                    child: Container(
                      color: theme.bg,
                      alignment: Alignment.centerLeft,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: AliyaSpacing.readable,
                          ),
                          child: HandwrittenText(
                            text: observation.content,
                            seed: observation.date,
                            style: AliyaTypography.hero.copyWith(
                              color: theme.text,
                              fontSize: 32.0,
                              height: 1.5,
                            ),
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
    );
  }
}

class _DateColumn extends StatelessWidget {
  final DateTime date;
  const _DateColumn({required this.date});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).aliya;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          DateFormat('MMM').format(date).toUpperCase(),
          style: AliyaTypography.caption.copyWith(
            color: theme.textMuted,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 2.0),
        Text(
          DateFormat('d').format(date),
          style: AliyaTypography.display.copyWith(
            color: theme.text,
            fontSize: 40.0,
            height: 1.0,
          ),
        ),
        const SizedBox(height: 2.0),
        Text(
          DateFormat('EEE').format(date),
          style: AliyaTypography.caption.copyWith(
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
    final theme = Theme.of(context).aliya;
    final l = AppLocalizations.of(context)!;

    return Container(
      decoration: BoxDecoration(
        color: theme.surface,
        border: Border.all(color: theme.border, width: 1.0),
        borderRadius: BorderRadius.circular(AliyaRadius.lg),
        boxShadow: AliyaShadows.soft,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
      child: Row(
        children: [
          AliyaHandIcon(
            AliyaHandIconData.cairn,
            size: 34.0,
            color: theme.textSecondary,
            seed: saved ? 12 : 40,
          ),
          const SizedBox(width: 14.0),
          Expanded(
            child: Text(
              saved ? l.todayShelfSaved : l.todayShelfUnsaved,
              style: AliyaTypography.label.copyWith(
                color: theme.textSecondary,
                height: 1.4,
              ),
            ),
          ),
          if (saved) ...[
            const SizedBox(width: 12.0),
            AliyaHandIcon(
              AliyaHandIconData.dot,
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
