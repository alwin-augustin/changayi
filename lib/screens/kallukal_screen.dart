import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:aliya/l10n/app_localizations.dart';
import '../../theme/tokens.dart';
import '../components/core/aliya_card.dart';
import '../components/core/aliya_icon.dart';
import '../components/core/aliya_hand_icon.dart';
import '../components/patterns/handwritten_text.dart';
import '../components/patterns/hand_underline.dart';
import '../components/patterns/reading_sheet.dart';
import '../components/patterns/saved_card.dart';
import '../models/saved_stone.dart';
import '../state/app_state.dart';

class KallukalScreen extends StatelessWidget {
  const KallukalScreen({super.key});

  String _formatStoneDate(BuildContext context, DateTime saved) {
    final l = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final isToday = saved.year == now.year &&
        saved.month == now.month &&
        saved.day == now.day;
    if (isToday) return l.stoneDateToday;
    return DateFormat('MMM d, y').format(saved);
  }

  void _remove(BuildContext context, SavedStoneWithObservation stone) {
    final l = AppLocalizations.of(context)!;
    final appState = AppStateProvider.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final originalIndex =
        appState.savedStones.indexWhere((s) => s.id == stone.id);
    appState.removeSavedStone(stone.id);

    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(l.stoneRemovedSnack),
        action: SnackBarAction(
          label: l.actionUndo,
          onPressed: () => appState.restoreSavedStone(
            stone,
            at: originalIndex < 0 ? 0 : originalIndex,
          ),
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _open(BuildContext context, SavedStoneWithObservation stone) {
    showReadingSheet(
      context: context,
      onDelete: () => _remove(context, stone),
      child: _StoneSheetContent(
        text: stone.text,
        date: _formatStoneDate(context, stone.savedAt),
        seed: stone.id,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).aliya;
    final appState = AppStateProvider.of(context);
    final saved = appState.savedStones;
    final l = AppLocalizations.of(context)!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AliyaSpacing.gutter,
        8.0,
        AliyaSpacing.gutter,
        28.0,
      ),
      children: [
        Text(
          l.stonesTitle.replaceAll('.', ''),
          style: AliyaTypography.title.copyWith(color: theme.text),
        ),
        const SizedBox(height: 3.0),
        Padding(
          padding: const EdgeInsets.only(left: 2.0),
          child: HandUnderline(width: 100.0, color: theme.text),
        ),
        const SizedBox(height: 8.0),
        Text(
          l.stonesSubtitle,
          style: AliyaTypography.label.copyWith(color: theme.textMuted),
        ),
        const SizedBox(height: 22.0),

        AliyaCard(
          variant: AliyaCardVariant.quiet,
          padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 18.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  AliyaHandIcon(
                    AliyaHandIconData.cairn,
                    size: 28.0,
                    color: theme.accent,
                    seed: 12,
                  ),
                  const SizedBox(width: 12.0),
                  Text(
                    '${saved.length}',
                    style: AliyaTypography.display.copyWith(
                      color: theme.text,
                      fontSize: 36.0,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2.0),
                    child: Text(
                      l.stonesCountLabel,
                      style: AliyaTypography.body
                          .copyWith(color: theme.textSecondary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10.0),
              Text(
                l.stonesCountSuffix,
                style: AliyaTypography.caption.copyWith(color: theme.textMuted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18.0),

        ...saved.map((s) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 14.0),
            child: SavedCard(
              text: s.text,
              date: _formatStoneDate(context, s.savedAt),
              onTap: () => _open(context, s),
              onDelete: () => _remove(context, s),
            ),
          );
        }),

        if (saved.isEmpty)
          Padding(
            padding:
                const EdgeInsets.symmetric(vertical: 40.0, horizontal: 20.0),
            child: Text(
              l.stonesEmptyState,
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
            AliyaHandIcon(AliyaHandIconData.cairn,
                size: 18.0, color: theme.textFaint, seed: 40),
            const SizedBox(width: 10.0),
            Text(
              l.stonesFooterText,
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

class _StoneSheetContent extends StatelessWidget {
  final String text;
  final String date;
  final Object seed;
  const _StoneSheetContent({
    required this.text,
    required this.date,
    required this.seed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).aliya;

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
        HandwrittenText(
          text: text,
          seed: seed,
          style: AliyaTypography.hero.copyWith(
            color: theme.text,
            fontSize: 30.0,
            height: 1.52,
          ),
        ),
        const SizedBox(height: 24.0),
        Row(
          children: [
            AliyaIcon(
              AliyaIconData.heart,
              size: 14.0,
              color: theme.accentSoft,
              fill: true,
            ),
            const SizedBox(width: 8.0),
            Text(
              date,
              style: AliyaTypography.caption.copyWith(color: theme.textMuted),
            ),
            const Spacer(),
            Text(
              '— അളിയാ',
              style: AliyaTypography.caption.copyWith(color: theme.textFaint),
            ),
          ],
        ),
      ],
    );
  }
}
