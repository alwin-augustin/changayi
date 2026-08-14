import 'package:flutter/material.dart';
import 'package:changayi/l10n/app_localizations.dart';
import '../../theme/tokens.dart';
import '../components/core/app_card.dart';
import '../components/core/app_icon.dart';
import '../components/core/app_hand_icon.dart';
import '../components/motion/margin_note.dart';
import '../components/motion/reveal.dart';
import '../components/patterns/hand_underline.dart';
import '../components/patterns/handwritten_text.dart';
import '../components/patterns/reading_sheet.dart';
import '../components/patterns/saved_card.dart';
import '../models/saved_stone.dart';
import '../state/app_state.dart';

class KallukalScreen extends StatelessWidget {
  const KallukalScreen({super.key});

  void _remove(BuildContext context, SavedStoneWithObservation stone) {
    final l = AppLocalizations.of(context)!;
    final appState = AppStateProvider.of(context);

    final originalIndex =
        appState.savedStones.indexWhere((s) => s.id == stone.id);
    appState.removeSavedStone(stone.id);

    showMarginNote(
      context,
      text: l.stoneRemovedSnack,
      actionLabel: l.actionUndo,
      onAction: () => appState.restoreSavedStone(
        stone,
        at: originalIndex < 0 ? 0 : originalIndex,
      ),
    );
  }

  /// The line under the count grows with the shelf — from an invitation at
  /// zero stones to a year's worth of quiet visits. Thresholds are the
  /// tiers' lower bounds.
  static String _shelfMessage(AppLocalizations l, int count) {
    if (count >= 365) return l.stonesShelf365;
    if (count >= 250) return l.stonesShelf250;
    if (count >= 150) return l.stonesShelf150;
    if (count >= 75) return l.stonesShelf75;
    if (count >= 40) return l.stonesShelf40;
    if (count >= 20) return l.stonesShelf20;
    if (count >= 10) return l.stonesShelf10;
    if (count >= 5) return l.stonesShelf5;
    if (count >= 2) return l.stonesShelf2;
    if (count == 1) return l.stonesShelf1;
    return l.stonesShelf0;
  }

  void _open(BuildContext context, SavedStoneWithObservation stone) {
    showReadingSheet(
      context: context,
      onDelete: () => _remove(context, stone),
      child: _StoneSheetContent(
        text: stone.text,
        seed: stone.id,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    final appState = AppStateProvider.of(context);
    final saved = appState.savedStones;
    final l = AppLocalizations.of(context)!;
    final isTablet = MediaQuery.sizeOf(context).width >= 600.0;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        isTablet ? 48.0 : AppSpacing.gutter,
        isTablet ? 18.0 : 8.0,
        isTablet ? 48.0 : AppSpacing.gutter,
        36.0,
      ),
      children: [
        Text(
          l.stonesTitle.replaceAll('.', ''),
          style: AppTypography.title.copyWith(
            color: theme.text,
            fontSize: isTablet ? 36.0 : 28.0,
          ),
        ),
        const SizedBox(height: 3.0),
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(left: 2.0),
            child: HandUnderline(
              width: isTablet ? 112.0 : 100.0,
              color: theme.text,
            ),
          ),
        ),
        const SizedBox(height: 8.0),
        Text(
          l.stonesSubtitle,
          style: AppTypography.label.copyWith(
            color: theme.textMuted,
            fontSize: isTablet ? 16.0 : 15.0,
          ),
        ),
        SizedBox(height: isTablet ? 28.0 : 22.0),

        AppCard(
          variant: AppCardVariant.quiet,
          padding: EdgeInsets.symmetric(
            vertical: isTablet ? 22.0 : 20.0,
            horizontal: isTablet ? 24.0 : 18.0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  AppHandIcon(
                    AppHandIconData.cairn,
                    size: isTablet ? 32.0 : 28.0,
                    color: theme.accent,
                    seed: 12,
                  ),
                  const SizedBox(width: 12.0),
                  // The count is written in the same hand as the rest of the
                  // page — a pencilled tally beside the cairn, not a stat.
                  Text(
                    '${saved.length}',
                    style: AppTypography.hand(
                      fontSize: isTablet ? 28.0 : 24.0,
                      height: 1.0,
                    ).copyWith(color: theme.text),
                  ),
                  const SizedBox(width: 8.0),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2.0),
                    child: Text(
                      l.stonesCountLabel,
                      style: AppTypography.body.copyWith(
                        color: theme.textSecondary,
                        fontSize: isTablet ? 19.0 : 18.0,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10.0),
              Text(
                _shelfMessage(l, saved.length),
                style: AppTypography.caption.copyWith(
                  color: theme.textMuted,
                  fontSize: isTablet ? 15.0 : 14.0,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: isTablet ? 24.0 : 18.0),

        if (!isTablet)
          ...saved.map((s) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 14.0),
              child: SavedCard(
                text: s.text,
                shareDate: s.savedAt,
                shareSeed: s.id,
                onTap: () => _open(context, s),
                onDelete: () => _remove(context, s),
              ),
            );
          })
        else
          for (int i = 0; i < saved.length; i += 2)
            Padding(
              padding: const EdgeInsets.only(bottom: 18.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SavedCard(
                      text: saved[i].text,
                      shareDate: saved[i].savedAt,
                      shareSeed: saved[i].id,
                      onTap: () => _open(context, saved[i]),
                      onDelete: () => _remove(context, saved[i]),
                    ),
                  ),
                  const SizedBox(width: 18.0),
                  Expanded(
                    child: (i + 1 < saved.length)
                        ? SavedCard(
                            text: saved[i + 1].text,
                            shareDate: saved[i + 1].savedAt,
                            shareSeed: saved[i + 1].id,
                            onTap: () => _open(context, saved[i + 1]),
                            onDelete: () => _remove(context, saved[i + 1]),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),

        if (saved.isEmpty)
          // Empty states fade in slowly with no movement — never "Ta-da!".
          Reveal(
            shift: 0,
            duration: AppMotion.slow,
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 40.0, horizontal: 20.0),
              child: Text(
                l.stonesEmptyState,
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(color: theme.textMuted),
              ),
            ),
          ),

        const SizedBox(height: 6.0),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppHandIcon(AppHandIconData.cairn,
                size: 18.0, color: theme.textFaint, seed: 40),
            const SizedBox(width: 10.0),
            Text(
              l.stonesFooterText,
              textAlign: TextAlign.center,
              style: AppTypography.hand(
                fontSize: 14.0,
                height: 1.7,
              ).copyWith(color: theme.textMuted),
            ),
          ],
        ),
      ],
    );
  }
}

class _StoneSheetContent extends StatelessWidget {
  final String text;
  final Object seed;
  const _StoneSheetContent({
    required this.text,
    required this.seed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24.0,
          height: 2.0,
          decoration: BoxDecoration(
            color: theme.accentSoft,
            borderRadius: BorderRadius.circular(1.0),
          ),
        ),
        const SizedBox(height: 20.0),
        ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: AppPrinciples.readingMeasure),
          child: HandwrittenText(
            text: text,
            seed: seed,
            style: AppTypography.hand(
              fontSize: 22.0,
              height: 1.6,
            ).copyWith(color: theme.text),
          ),
        ),
        // Silence principle — minimum breathing room after an observation.
        const SizedBox(height: AppPrinciples.silenceMin),
        Row(
          children: [
            AppIcon(
              AppIconData.heart,
              size: 14.0,
              color: theme.accentSoft,
              fill: true,
            ),
            const Spacer(),
            Text(
              '— ചങ്ങായി',
              style: AppTypography.caption.copyWith(color: theme.textFaint),
            ),
          ],
        ),
      ],
    );
  }
}
