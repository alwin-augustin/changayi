import 'package:flutter/material.dart';
import 'package:changayi/l10n/app_localizations.dart';
import '../../theme/tokens.dart';
import '../components/core/app_button.dart';
import '../components/core/app_card.dart';
import '../components/core/app_hand_icon.dart';
import '../components/core/changayi_logo.dart';
import '../components/forms/app_text_field.dart';
import '../components/motion/margin_note.dart';
import '../components/motion/motion_scope.dart';
import '../components/motion/paper_sheet.dart';
import '../components/motion/pencil_stroke_loading.dart';
import '../components/motion/reveal.dart';
import '../components/motion/stone_drift.dart';
import '../components/patterns/action_bar.dart';
import '../components/patterns/share_sheet.dart';
import '../composition/home_renderer.dart';
import '../models/note.dart';
import '../models/observation.dart';
import '../state/app_state.dart';
import '../state/reading_prefs.dart';
import '../utils/analytics_service.dart';
import '../utils/ml_date.dart';

/// Today — one quiet page with one daily observation.
///
/// The stone mark sits top-left as a quiet publisher signature, balanced on the
/// right by today's handwritten Malayalam date. Actions enter only after the
/// line has finished arriving.
class TodayScreen extends StatelessWidget {
  final VoidCallback onSettings;
  final AnalyticsService analytics;
  final ReadingPrefsController? readingPrefs;

  const TodayScreen({
    super.key,
    required this.onSettings,
    this.analytics = const NoOpAnalyticsService(),
    this.readingPrefs,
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
      readingPrefs: readingPrefs,
      onToggleSave: (bookmarkKey) => _toggleSave(context, bookmarkKey),
    );
  }
}

class _TodayObservationView extends StatefulWidget {
  final Observation observation;
  final bool saved;
  final bool isTablet;
  final AnalyticsService analytics;
  final ReadingPrefsController? readingPrefs;
  final ValueChanged<GlobalKey> onToggleSave;

  const _TodayObservationView({
    super.key,
    required this.observation,
    required this.saved,
    required this.isTablet,
    required this.analytics,
    this.readingPrefs,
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

  void _handleReadingComplete() {
    if (!_readingDone.value) {
      _readingDone.value = true;
    }

    final prefs = widget.readingPrefs;
    if (prefs == null || prefs.firstStoneHintSeen || widget.saved) return;

    final appState = AppStateProvider.read(context);
    prefs.markFirstStoneHintSeen();
    if (appState.savedStones.isNotEmpty) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      if (l == null) return;
      showMarginNote(
        context,
        text: l.firstStoneHint,
        icon: AppHandIconData.pebble,
      );
    });
  }

  Future<void> _openQuickNote(BuildContext context, Observation observation) {
    return showPaperSheet<void>(
      context: context,
      builder: (_) => _LinkedNoteComposerSheet(
        observation: observation,
        onSaved: () {
          if (!mounted) return;
          final l = AppLocalizations.of(context);
          if (l != null) {
            showMarginNote(context, text: l.noteSavedNote);
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final observation = widget.observation;
    final theme = Theme.of(context).app;
    final todayDate = formatMlDate(DateTime.now());
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);

    Widget buildBody({required bool compactHeight}) {
      return Column(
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
                  // The stone mark is the page's publisher signature, balanced
                  // by today's date in muted ink so the observation keeps the
                  // whole page to itself.
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      ChangayiLogo(
                        size: 26.0,
                        color: ChangayiLogo.variantFor(context),
                      ),
                      const SizedBox(width: 12.0),
                      Flexible(
                        child: Text(
                          todayDate,
                          softWrap: false,
                          overflow: TextOverflow.fade,
                          style: AppTypography.caption.copyWith(
                            color: theme.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: widget.isTablet ? 32.0 : (compactHeight ? 14.0 : 22.0)),

                  CompositionRenderer(
                    observation: observation,
                    seed: observation.date,
                    readingDone: _readingDone,
                    fontScaleMultiplier:
                        widget.readingPrefs?.fontScaleMultiplier ?? 1.0,
                    typewriterEnabled:
                        widget.readingPrefs?.typewriterEnabled ?? true,
                    onComplete: _handleReadingComplete,
                  ),

                  SizedBox(
                    height: compactHeight ? 16.0 : AppPrinciples.silence,
                  ),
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
                              onNote: widget.readingPrefs != null
                                  ? () => _openQuickNote(context, observation)
                                  : null,
                              isBookmarked: widget.saved,
                              bookmarkKey: _bookmarkKey,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  SizedBox(height: compactHeight ? 16.0 : 28.0),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final compactHeight = constraints.maxHeight < 620.0 || textScale > 1.2;
        return buildBody(compactHeight: compactHeight);
      },
    );
  }
}

class _LinkedNoteComposerSheet extends StatefulWidget {
  final Observation observation;
  final VoidCallback onSaved;

  const _LinkedNoteComposerSheet({
    required this.observation,
    required this.onSaved,
  });

  @override
  State<_LinkedNoteComposerSheet> createState() =>
      _LinkedNoteComposerSheetState();
}

class _LinkedNoteComposerSheetState extends State<_LinkedNoteComposerSheet> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final raw = _controller.text.trim();
    if (raw.isEmpty) {
      Navigator.of(context).pop();
      return;
    }

    final now = DateTime.now();
    AppStateProvider.read(context).addNote(
      Note(
        id: now.microsecondsSinceEpoch.toString(),
        observationId: widget.observation.id,
        content: raw,
        createdAt: now,
        updatedAt: now,
      ),
    );
    Navigator.of(context).pop();
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context).app;
    final isTablet = MediaQuery.sizeOf(context).width >= 600.0;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        isTablet ? 32.0 : 16.0,
        16.0,
        isTablet ? 32.0 : 16.0,
        bottomInset + 16.0,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: isTablet ? 520.0 : double.infinity,
        ),
        child: AppCard(
          variant: AppCardVariant.raised,
          padding: const EdgeInsets.all(20.0),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.linkedObservationLabel,
                  style: AppTypography.caption.copyWith(color: theme.textMuted),
                ),
                const SizedBox(height: 6.0),
                Text(
                  widget.observation.content,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body.copyWith(
                    color: theme.textSecondary,
                    fontSize: 14.0,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 14.0),
                Container(height: 1.0, color: theme.hairline),
                const SizedBox(height: 12.0),
                AppTextField(
                  controller: _controller,
                  variant: AppTextFieldVariant.paper,
                  hintText: l.notesComposeHint,
                  maxLines: 5,
                ),
                const SizedBox(height: 16.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    AppButton(
                      label: l.actionCancel,
                      variant: AppButtonVariant.ghost,
                      size: AppButtonSize.sm,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 10.0),
                    AppButton(
                      label: l.actionSave,
                      variant: AppButtonVariant.ink,
                      size: AppButtonSize.sm,
                      onPressed: _save,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
