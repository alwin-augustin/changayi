import 'package:flutter/material.dart';
import 'package:changayi/l10n/app_localizations.dart';
import '../../theme/tokens.dart';
import '../components/core/changayi_logo.dart';
import '../components/motion/motion_scope.dart';
import '../components/motion/pencil_stroke_loading.dart';
import '../components/motion/reveal.dart';
import '../components/motion/margin_note.dart';
import '../components/motion/stone_drift.dart';
import '../components/patterns/action_bar.dart';
import '../components/patterns/share_sheet.dart';
import '../composition/home_renderer.dart';
import '../models/observation.dart';
import '../state/app_state.dart';
import '../utils/analytics_service.dart';

class TodayScreen extends StatelessWidget {
  final VoidCallback onSettings;
  final AnalyticsService analytics;

  const TodayScreen({
    super.key,
    required this.onSettings,
    this.analytics = const NoOpAnalyticsService(),
  });

  /// The signature moment: saving sends a stone drifting into the cairn.
  /// Un-saving is silent — the label settling back is the acknowledgment.
  void _toggleSave(BuildContext context, GlobalKey bookmarkKey) {
    final appState = AppStateProvider.read(context);
    final wasSaved = appState.isCurrentSaved;
    appState.toggleSave();
    if (wasSaved) return;

    final l = AppLocalizations.of(context)!;
    driftStoneToCairn(
      context,
      from: bookmarkKey,
      onLanded: () {
        if (context.mounted) showMarginNote(context, text: l.stoneAddedNote);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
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

    final isTablet = MediaQuery.sizeOf(context).width >= 600.0;

    return _TodayObservationView(
      key: ValueKey<String>(observation.id),
      observation: observation,
      saved: appState.isCurrentSaved,
      isTablet: isTablet,
      analytics: analytics,
      onToggleSave: (bookmarkKey) => _toggleSave(context, bookmarkKey),
    );
  }
}

class _TodayObservationView extends StatefulWidget {
  final Observation observation;
  final bool saved;
  final bool isTablet;
  final AnalyticsService analytics;
  final ValueChanged<GlobalKey> onToggleSave;

  const _TodayObservationView({
    super.key,
    required this.observation,
    required this.saved,
    required this.isTablet,
    required this.analytics,
    required this.onToggleSave,
  });

  @override
  State<_TodayObservationView> createState() => _TodayObservationViewState();
}

class _TodayObservationViewState extends State<_TodayObservationView> {
  final GlobalKey _bookmarkKey = GlobalKey();

  /// Pause principle — actions and motif reveal wait until the observation is
  /// fully written, resetting cleanly whenever the active observation changes.
  final ValueNotifier<bool> _readingDone = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.analytics.observationRead(
          date: widget.observation.publishDate,
          category: widget.observation.category,
        );
      }
    });
  }

  @override
  void dispose() {
    _readingDone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final observation = widget.observation;

    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  widget.isTablet ? 56.0 : AppSpacing.gutter,
                  widget.isTablet ? 20.0 : 10.0,
                  widget.isTablet ? 56.0 : AppSpacing.gutter,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // The stone mark is the page's publisher signature. It
                    // stays small and quiet — the observation is the page.
                    ChangayiLogo(
                      size: 26.0,
                      color: ChangayiLogo.variantFor(context),
                    ),
                    SizedBox(height: widget.isTablet ? 32.0 : 22.0),

                    CompositionRenderer(
                      observation: observation,
                      seed: observation.date,
                      readingDone: _readingDone,
                      onComplete: () {
                        if (!_readingDone.value) {
                          _readingDone.value = true;
                        }
                      },
                    ),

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
                                onShare: () {
                                  widget.analytics.shareStarted(
                                    category: observation.category,
                                    date: observation.publishDate,
                                  );
                                  // The slip is shown before it leaves —
                                  // paper or charcoal, picture or words.
                                  showShareSheet(
                                    context: context,
                                    observation: observation,
                                    seed: observation.date,
                                    analytics: widget.analytics,
                                  );
                                },
                                onBookmark: () =>
                                    widget.onToggleSave(_bookmarkKey),
                                isBookmarked: widget.saved,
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
