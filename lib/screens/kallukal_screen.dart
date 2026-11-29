import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:changayi/l10n/app_localizations.dart';
import '../../theme/tokens.dart';
import '../components/core/app_card.dart';
import '../components/core/app_icon.dart';
import '../components/core/app_hand_icon.dart';
import '../components/core/changayi_logo.dart';
import '../components/motion/margin_note.dart';
import '../components/motion/motion_scope.dart';
import '../components/motion/reveal.dart';
import '../components/patterns/hand_underline.dart';
import '../components/patterns/handwritten_text.dart';
import '../components/patterns/reading_sheet.dart';
import '../components/patterns/saved_card.dart';
import '../components/patterns/share_sheet.dart';
import '../models/note.dart';
import '../models/saved_stone.dart';
import '../state/app_state.dart';
import '../time_index/time_index_mode.dart';
import '../time_index/time_trail_button.dart';
import '../time_index/widgets/time_index_panel.dart';
import '../utils/ml_date.dart';

const int _kKallukalInitial = 10;
const int _kKallukalStep = 12;

class KallukalScreen extends StatefulWidget {
  const KallukalScreen({super.key});

  @override
  State<KallukalScreen> createState() => _KallukalScreenState();
}

class _KallukalScreenState extends State<KallukalScreen> {
  bool _indexOpen = false;
  int _visibleCount = _kKallukalInitial;

  void _revealMore() {
    setState(() => _visibleCount += _kKallukalStep);
  }

  void _toggleTimeIndex() {
    setState(() => _indexOpen = !_indexOpen);
    if (_indexOpen) {
      AppStateProvider.read(context)
          .analytics
          .timeIndexOpened(screen: 'stones');
    }
  }

  void _remove(BuildContext context, SavedStoneWithObservation stone) {
    final l = AppLocalizations.of(context)!;
    final appState = AppStateProvider.read(context);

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
    final appState = AppStateProvider.read(context);
    final linkedNotes = appState.notesForObservation(stone.id);

    showReadingSheet(
      context: context,
      onShare: () {
        appState.analytics.shareStarted(
          category: stone.observation.category,
          date: stone.observation.publishDate,
        );
        showShareSheet(
          context: context,
          observation: stone.observation,
          seed: stone.id,
          analytics: appState.analytics,
        );
      },
      onDelete: () => _remove(context, stone),
      child: _StoneSheetContent(
        text: stone.text,
        seed: stone.id,
        savedAt: stone.savedAt,
        linkedNotes: linkedNotes,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    final appState = AppStateProvider.of(context);
    final saved = appState.savedStones;
    final timeIndex = appState.stonesTimeIndex;
    final l = AppLocalizations.of(context)!;
    final isTablet = MediaQuery.sizeOf(context).width >= 600.0;

    // Primary listing: newest saved stones first across months, paginated.
    final shownCount = math.min(_visibleCount, saved.length);
    final visibleStones = saved.take(shownCount).toList();
    final hasMore = shownCount < saved.length;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        isTablet ? 48.0 : AppSpacing.gutter,
        isTablet ? 18.0 : 8.0,
        isTablet ? 48.0 : AppSpacing.gutter,
        36.0,
      ),
      children: [
        // Editorial header, same shape as Notes — but no `+` here: stones
        // are gathered on the Today page. Only the trail looks backward.
        Semantics(
          explicitChildNodes: true,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Semantics(
                  container: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          l.stonesTitle.replaceAll('.', ''),
                          style: AppTypography.title.copyWith(
                            color: theme.text,
                            fontSize: isTablet ? 32.0 : 24.0,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5.0),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 2.0),
                          child: HandUnderline(
                            width: isTablet ? 96.0 : 84.0,
                            strokeWidth: 1.8,
                            color: theme.accent.withValues(alpha: 0.72),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10.0),
                      Text(
                        l.stonesSubtitle,
                        style: AppTypography.label.copyWith(
                          color: theme.textMuted,
                          fontSize: isTablet ? 16.0 : 15.0,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (saved.isNotEmpty)
                TimeTrailButton(
                  isOpen: _indexOpen,
                  mode: TimeIndexMode.stones,
                  openLabel: l.timeTrailStonesLabel,
                  closeLabel: l.timeTrailCloseLabel,
                  onPressed: _toggleTimeIndex,
                ),
            ],
          ),
        ),
        SizedBox(height: isTablet ? 28.0 : 22.0),

        AnimatedSize(
          duration: context.motion(AppMotion.reading),
          curve: AppMotion.standard,
          alignment: Alignment.topCenter,
          child: _indexOpen && timeIndex.isNotEmpty
              ? TimeIndexPanel(
                  years: timeIndex,
                  mode: TimeIndexMode.stones,
                  previewFor: (id) {
                    for (final s in saved) {
                      if (s.id == id) return s.text;
                    }
                    return null;
                  },
                  onDaySelected: (day) {
                    final id = day.entryIds.first;
                    for (final s in saved) {
                      if (s.id == id) {
                        _open(context, s);
                        return;
                      }
                    }
                  },
                  onClose: () => setState(() => _indexOpen = false),
                )
              : const SizedBox(width: double.infinity),
        ),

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

        if (!_indexOpen && !isTablet)
          ...visibleStones.map((s) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 14.0),
              child: SavedCard(
                observation: s.observation,
                shareDate: s.savedAt,
                shareSeed: s.id,
                onTap: () => _open(context, s),
                onDelete: () => _remove(context, s),
              ),
            );
          })
        else if (!_indexOpen)
          for (int i = 0; i < visibleStones.length; i += 2)
            Padding(
              padding: const EdgeInsets.only(bottom: 18.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SavedCard(
                      observation: visibleStones[i].observation,
                      shareDate: visibleStones[i].savedAt,
                      shareSeed: visibleStones[i].id,
                      onTap: () => _open(context, visibleStones[i]),
                      onDelete: () => _remove(context, visibleStones[i]),
                    ),
                  ),
                  const SizedBox(width: 18.0),
                  Expanded(
                    child: (i + 1 < visibleStones.length)
                        ? SavedCard(
                            observation: visibleStones[i + 1].observation,
                            shareDate: visibleStones[i + 1].savedAt,
                            shareSeed: visibleStones[i + 1].id,
                            onTap: () => _open(context, visibleStones[i + 1]),
                            onDelete: () => _remove(context, visibleStones[i + 1]),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),

        if (!_indexOpen && hasMore)
          Semantics(
            button: true,
            label: l.timeIndexShowMore,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _revealMore,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 9.0),
                child: Center(
                  child: Text(
                    l.timeIndexShowMore,
                    style: AppTypography.hand(
                      fontSize: 15.0,
                      height: 1.3,
                    ).copyWith(color: theme.textMuted),
                  ),
                ),
              ),
            ),
          ),

        if (saved.isEmpty)
          // Empty states fade in slowly with no movement — never "Ta-da!".
          // The stone itself is the illustration: an empty cairn waiting.
          Reveal(
            shift: 0,
            duration: AppMotion.slow,
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 40.0, horizontal: 20.0),
              child: Column(
                children: [
                  ChangayiLogo(
                    size: 48.0,
                    color: ChangayiLogo.variantFor(context),
                  ),
                  const SizedBox(height: AppPrinciples.silenceMin),
                  Text(
                    l.stonesEmptyState,
                    textAlign: TextAlign.center,
                    style:
                        AppTypography.body.copyWith(color: theme.textMuted),
                  ),
                ],
              ),
            ),
          ),

        const SizedBox(height: 6.0),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppHandIcon(AppHandIconData.cairn,
                size: 18.0, color: theme.textMuted, seed: 40),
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
  final DateTime savedAt;
  final List<Note> linkedNotes;

  const _StoneSheetContent({
    required this.text,
    required this.seed,
    required this.savedAt,
    this.linkedNotes = const [],
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    final l = AppLocalizations.of(context)!;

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
              color: theme.accent,
              fill: true,
            ),
            const SizedBox(width: 8.0),
            Text(
              formatMlDate(savedAt),
              style: AppTypography.caption.copyWith(color: theme.textMuted),
            ),
            const Spacer(),
            Text(
              '— ചങ്ങായി',
              style: AppTypography.caption.copyWith(color: theme.textMuted),
            ),
          ],
        ),
        if (linkedNotes.isNotEmpty) ...[
          const SizedBox(height: 22.0),
          Container(height: 1.0, color: theme.hairline),
          const SizedBox(height: 16.0),
          Text(
            l.stoneLinkedNotesLabel,
            style: AppTypography.caption.copyWith(color: theme.textMuted),
          ),
          const SizedBox(height: 10.0),
          for (final note in linkedNotes)
            Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    note.content,
                    style: AppTypography.hand(
                      fontSize: 16.0,
                      height: 1.55,
                    ).copyWith(color: theme.textSecondary),
                  ),
                  const SizedBox(height: 4.0),
                  Text(
                    formatMlDate(note.createdAt),
                    style: AppTypography.caption.copyWith(
                      color: theme.textMuted,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}
