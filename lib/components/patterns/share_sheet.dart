import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:changayi/l10n/app_localizations.dart';

import '../../models/observation.dart';
import '../../theme/tokens.dart';
import '../../utils/analytics_service.dart';
import '../../utils/share_utils.dart';
import '../core/app_button.dart';
import '../core/app_hand_icon.dart';
import '../core/app_icon_button.dart';
import '../motion/margin_note.dart';
import '../motion/motion_scope.dart';
import '../motion/paper_sheet.dart';
import 'share_card.dart';

/// Shows the observation as the object it is about to become, and lets the
/// reader choose the sheet it is written on before it leaves the app.
///
/// Sharing used to be blind: a tap fired the OS sheet with a PNG the user had
/// never seen. Here the slip is on the desk first — paper or charcoal — and
/// the reader either sends the picture or takes the words.
///
/// Opens with the Lift verb (see [showPaperSheet]); the choice is made on the
/// sheet and acted on after it settles back down, so the OS share sheet and
/// the margin note never fight the dialog for the screen.
Future<void> showShareSheet({
  required BuildContext context,
  required Observation observation,
  required Object seed,
  AnalyticsService analytics = const NoOpAnalyticsService(),
}) async {
  final initialMood = Theme.of(context).brightness == Brightness.dark
      ? ShareMood.charcoal
      : ShareMood.paper;

  final choice = await showPaperSheet<_ShareChoice>(
    context: context,
    builder: (sheetContext) => _ShareSheet(
      observation: observation,
      seed: seed,
      initialMood: initialMood,
    ),
  );

  if (choice == null || !context.mounted) return;
  analytics.shareCompleted(method: choice.action.name, mood: choice.mood.name);

  final text = observation.content;

  switch (choice.action) {
    case _ShareAction.image:
      await ShareUtils.shareBuiltWidget(
        context,
        ShareCard(observation: observation, seed: seed, mood: choice.mood),
        text: buildShareText(text),
      );
    case _ShareAction.copy:
      await Clipboard.setData(ClipboardData(text: buildShareText(text)));
      if (!context.mounted) return;
      showMarginNote(
        context,
        text: AppLocalizations.of(context)!.shareCopiedNote,
        icon: AppHandIconData.pebble,
      );
  }
}

enum _ShareAction { image, copy }

class _ShareChoice {
  final _ShareAction action;
  final ShareMood mood;

  const _ShareChoice(this.action, this.mood);
}

class _ShareSheet extends StatefulWidget {
  final Observation observation;
  final Object seed;
  final ShareMood initialMood;

  const _ShareSheet({
    required this.observation,
    required this.seed,
    required this.initialMood,
  });

  @override
  State<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends State<_ShareSheet> {
  late ShareMood _mood = widget.initialMood;

  void _choose(_ShareAction action) =>
      Navigator.of(context).pop(_ShareChoice(action, _mood));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    final l = AppLocalizations.of(context)!;
    final size = MediaQuery.of(context).size;

    final isTablet = size.width >= 600.0;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: size.height * (isTablet ? 0.85 : 0.9),
        maxWidth: isTablet ? 560.0 : double.infinity,
      ),
      child: Container(
        width: isTablet ? 560.0 : double.infinity,
        decoration: BoxDecoration(
          color: theme.bg,
          borderRadius: isTablet
              ? BorderRadius.circular(AppRadius.xl)
              : const BorderRadius.vertical(
                  top: Radius.circular(AppRadius.xl),
                ),
          border: Border.all(color: theme.hairline, width: 1.0),
          boxShadow: isTablet ? AppShadows.card : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Same calm chrome as the reading sheet: one close glyph, no
            // drag handle — the sheet lifts and settles, it is not dragged.
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutterTight,
                12.0,
                AppSpacing.gutterTight,
                0.0,
              ),
              child: AppIconButton(
                handIcon: AppHandIconData.x,
                size: AppIconButtonSize.sm,
                variant: AppIconButtonVariant.ghost,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),

            // The slip itself, at the size it will be shared — scaled down,
            // not redrawn, so what is previewed is exactly what is captured.
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gutter,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: size.height * 0.42),
                    // Settle — the sheet changes material with a fade, never
                    // a flip or a slide.
                    child: AnimatedSwitcher(
                      duration: context.motion(AppMotion.normal),
                      switchInCurve: AppMotion.standard,
                      switchOutCurve: AppMotion.standard,
                      child: FittedBox(
                        key: ValueKey(_mood),
                        fit: BoxFit.contain,
                        child: SizedBox(
                          width: ShareCard.outputWidth,
                          child: RepaintBoundary(
                            child: ShareCard(
                              observation: widget.observation,
                              seed: widget.seed,
                              mood: _mood,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                20.0,
                AppSpacing.gutter,
                AppSpacing.s7,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l.shareSheetHint,
                    style: AppTypography.caption.copyWith(
                      color: theme.textMuted,
                    ),
                  ),
                  const SizedBox(height: 10.0),
                  Row(
                    children: [
                      _MoodChoice(
                        label: l.shareMoodPaper,
                        selected: _mood == ShareMood.paper,
                        onPressed: () =>
                            setState(() => _mood = ShareMood.paper),
                      ),
                      const SizedBox(width: 8.0),
                      _MoodChoice(
                        label: l.shareMoodCharcoal,
                        selected: _mood == ShareMood.charcoal,
                        onPressed: () =>
                            setState(() => _mood = ShareMood.charcoal),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // The words on their own, for a thread that wants text.
                      AppButton(
                        label: l.actionCopyText,
                        variant: AppButtonVariant.ghost,
                        size: AppButtonSize.md,
                        onPressed: () => _choose(_ShareAction.copy),
                      ),
                      const SizedBox(width: 10.0),
                      AppButton(
                        label: l.actionShareStone,
                        variant: AppButtonVariant.ink,
                        size: AppButtonSize.md,
                        onPressed: () => _choose(_ShareAction.image),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One of the two sheets. Selection is carried by the ink fill, not by a tick
/// or a ring — the same way the theme list marks the surface in use.
class _MoodChoice extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onPressed;

  const _MoodChoice({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      child: AppButton(
        label: label,
        variant: selected ? AppButtonVariant.ink : AppButtonVariant.outline,
        size: AppButtonSize.sm,
        onPressed: onPressed,
      ),
    );
  }
}
