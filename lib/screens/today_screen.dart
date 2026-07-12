import 'package:flutter/material.dart';
import 'package:app/l10n/app_localizations.dart';
import '../../theme/tokens.dart';
import '../components/motion/motion_scope.dart';
import '../components/motion/pencil_stroke_loading.dart';
import '../components/motion/reveal.dart';
import '../components/motion/margin_note.dart';
import '../components/motion/stone_drift.dart';
import '../components/patterns/typewriter_handwritten_text.dart';
import '../components/patterns/hand_underline.dart';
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
  final GlobalKey _bookmarkKey = GlobalKey();

  /// Pause principle — actions stay hidden until the observation is fully
  /// written, so reading is never followed immediately by interaction.
  final ValueNotifier<bool> _readingDone = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _readingDone.dispose();
    super.dispose();
  }

  DateTime _observationDate(String publishDate) {
    return DateTime.tryParse(publishDate) ?? DateTime.now();
  }

  /// The signature moment: saving sends a stone drifting into the cairn.
  /// Un-saving is silent — the label settling back is the acknowledgment.
  void _toggleSave() {
    final appState = AppStateProvider.of(context);
    final wasSaved = appState.isCurrentSaved;
    appState.toggleSave();
    if (wasSaved) return;

    final l = AppLocalizations.of(context)!;
    driftStoneToCairn(
      context,
      from: _bookmarkKey,
      onLanded: () {
        if (mounted) showMarginNote(context, text: l.stoneAddedNote);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    final l = AppLocalizations.of(context)!;
    final appState = AppStateProvider.of(context);

    if (appState.errorMessage != null) {
      // Empty/error states fade in slowly with no movement — never "Ta-da!".
      return Reveal(
        shift: 0,
        duration: AppMotion.slow,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
            child: Text(
              appState.errorMessage!,
              textAlign: TextAlign.center,
              style: AppTypography.body.copyWith(color: theme.textSecondary),
            ),
          ),
        ),
      );
    }

    if (appState.isLoading) {
      return const Center(child: PencilStrokeLoading());
    }

    final observation = appState.currentObservation;
    if (observation == null) return const SizedBox();

    final date = _observationDate(observation.publishDate);
    final saved = appState.isCurrentSaved;
    final viewportHeight = MediaQuery.sizeOf(context).height;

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

                    // The observation — Chilanka, generous. Memory principle:
                    // it holds 25–35% of the viewport; longer observations
                    // scale down to fit rather than clip. Reading principle:
                    // the measure never exceeds ~45 characters.
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight:
                                viewportHeight * AppPrinciples.observationVhMin,
                            maxHeight:
                                viewportHeight * AppPrinciples.observationVhMax,
                          ),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: AppPrinciples.readingMeasure,
                                ),
                                child: TypewriterHandwrittenText(
                                  text: observation.content,
                                  seed: observation.date,
                                  onComplete: () {
                                    if (!_readingDone.value) {
                                      _readingDone.value = true;
                                    }
                                  },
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
                      ),
                    ),

                    // Silence principle — nothing crowds an observation. The
                    // primary action sits a full pause below (72dp rhythm).
                    const SizedBox(height: AppPrinciples.silence),
                    // Pause principle — actions arrive only after reading ends.
                    ValueListenableBuilder<bool>(
                      valueListenable: _readingDone,
                      builder: (context, isDone, child) {
                        return AnimatedOpacity(
                          opacity: isDone ? 1.0 : 0.0,
                          duration: context.motion(AppMotion.slow),
                          curve: AppMotion.standard,
                          child: IgnorePointer(
                            ignoring: !isDone,
                            child: ExcludeSemantics(
                              excluding: !isDone,
                              child: ActionBar(
                                onShare: () =>
                                    ShareUtils.shareWidgetAsImage(_shareKey),
                                onBookmark: _toggleSave,
                                isBookmarked: saved,
                                bookmarkKey: _bookmarkKey,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 28.0),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
