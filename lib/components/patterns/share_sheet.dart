import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:changayi/l10n/app_localizations.dart';

import '../../models/observation.dart';
import '../../share_card/domain/share_card_format.dart';
import '../../share_card/domain/share_card_spec.dart';
import '../../share_card/domain/share_card_style.dart';
import '../../share_card/rendering/share_card_view.dart';
import '../../theme/tokens.dart';
import '../../utils/analytics_service.dart';
import '../../utils/share_utils.dart';
import '../core/app_button.dart';
import '../core/app_hand_icon.dart';
import '../core/app_icon_button.dart';
import '../motion/margin_note.dart';
import '../motion/motion_scope.dart';
import '../motion/paper_sheet.dart';

/// Shows the observation as the object it is about to become, and lets the
/// reader choose the page it is written on before it leaves the app.
///
/// Six curated compositions, two canvas formats, light or dark paper — all
/// previewed with today's actual observation, never a placeholder. No
/// free-form editing: Changayi handles the design, the reader picks the
/// mood.
///
/// Opens with the Lift verb (see [showPaperSheet]); the choice is acted on
/// after the sheet settles back down, so the OS share sheet and the margin
/// note never fight the dialog for the screen.
Future<void> showShareSheet({
  required BuildContext context,
  required Observation observation,
  required Object seed,
  AnalyticsService analytics = const NoOpAnalyticsService(),
}) async {
  final initialSurface = ShareCardSurface.fromBrightness(
    Theme.of(context).brightness,
  );

  final choice = await showPaperSheet<_ShareChoice>(
    context: context,
    builder: (sheetContext) => _ShareSheet(
      observation: observation,
      seed: seed,
      initialSurface: initialSurface,
    ),
  );

  if (choice == null || !context.mounted) return;
  final text = observation.content;

  switch (choice.action) {
    case _ShareAction.image:
      final shared = await ShareUtils.shareBuiltWidget(
        context,
        RepaintBoundary(
          child: ShareCardView(
            observation: observation,
            style: choice.style,
            format: choice.format,
            surface: choice.surface,
          ),
        ),
        text: buildShareText(text),
      );
      if (shared) {
        analytics.shareCompleted(
          method: choice.action.name,
          style: choice.style.name,
          format: switch (choice.format) {
            ShareCardFormat.portrait4x5 => '4x5',
            ShareCardFormat.story9x16 => '9x16',
          },
          surface: choice.surface.name,
        );
      } else if (context.mounted) {
        // The paper never made it out of the app; the words still can.
        await ShareUtils.shareText(buildShareText(text));
        analytics.shareCompleted(
          method: 'text_fallback',
          style: choice.style.name,
          format: switch (choice.format) {
            ShareCardFormat.portrait4x5 => '4x5',
            ShareCardFormat.story9x16 => '9x16',
          },
          surface: choice.surface.name,
        );
      }
    case _ShareAction.copy:
      await Clipboard.setData(ClipboardData(text: buildShareText(text)));
      analytics.shareCompleted(
        method: choice.action.name,
        style: choice.style.name,
        format: switch (choice.format) {
          ShareCardFormat.portrait4x5 => '4x5',
          ShareCardFormat.story9x16 => '9x16',
        },
        surface: choice.surface.name,
      );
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
  final ShareCardStyle style;
  final ShareCardFormat format;
  final ShareCardSurface surface;

  const _ShareChoice(this.action, this.style, this.format, this.surface);
}

class _ShareSheet extends StatefulWidget {
  final Observation observation;
  final Object seed;
  final ShareCardSurface initialSurface;

  const _ShareSheet({
    required this.observation,
    required this.seed,
    required this.initialSurface,
  });

  @override
  State<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends State<_ShareSheet> {
  static ShareCardStyle _lastStyle = ShareCardStyle.defaultStyle;
  static ShareCardFormat _lastFormat = ShareCardFormat.portrait4x5;

  late ShareCardStyle _style = _lastStyle;
  late ShareCardFormat _format = _lastFormat;
  late ShareCardSurface _surface = widget.initialSurface;

  void _choose(_ShareAction action) {
    _lastStyle = _style;
    _lastFormat = _format;
    Navigator.of(context).pop(
      _ShareChoice(action, _style, _format, _surface),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    final l = AppLocalizations.of(context)!;
    final size = MediaQuery.sizeOf(context);

    final isTablet = size.width >= 600.0;

    String styleName(ShareCardStyle s) => switch (s) {
          ShareCardStyle.shantham => l.styleShantham,
          ShareCardStyle.thaal => l.styleThaal,
          ShareCardStyle.kurippu => l.styleKurippu,
          ShareCardStyle.idavela => l.styleIdavela,
          ShareCardStyle.ozhukku => l.styleOzhukku,
          ShareCardStyle.ormma => l.styleOrmma,
        };

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: size.height * (isTablet ? 0.88 : 0.92),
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
                10.0,
                AppSpacing.gutterTight,
                0.0,
              ),
              child: Semantics(
                button: true,
                label: l.actionClose,
                child: AppIconButton(
                  handIcon: AppHandIconData.x,
                  size: AppIconButtonSize.sm,
                  variant: AppIconButtonVariant.ghost,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
            ),

            // The card itself, at the size it will be shared — scaled down,
            // not redrawn, so what is previewed is exactly what is captured.
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gutter,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: size.height * 0.36),
                    // Settle — the card changes with a fade, never a flip.
                    child: AnimatedSwitcher(
                      duration: context.motion(AppMotion.normal),
                      switchInCurve: AppMotion.standard,
                      switchOutCurve: AppMotion.standard,
                      child: FittedBox(
                        key: ValueKey((_style, _format, _surface)),
                        fit: BoxFit.contain,
                        child: SizedBox(
                          width: _format.width,
                          child: ShareCardView(
                            observation: widget.observation,
                            style: _style,
                            format: _format,
                            surface: _surface,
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
                14.0,
                AppSpacing.gutter,
                AppSpacing.s6,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l.shareStyleLabel,
                    style:
                        AppTypography.caption.copyWith(color: theme.textMuted),
                  ),
                  const SizedBox(height: 8.0),

                  // Six live previews in a horizontal strip so every 4:5 card
                  // stays true to aspect and large enough to read its layout.
                  Semantics(
                    label: l.shareStyleLabel,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var i = 0;
                              i < ShareCardStyle.pickerOrder.length;
                              i++) ...[
                            if (i > 0) const SizedBox(width: 10.0),
                            _StyleTile(
                              width: isTablet ? 78.0 : 72.0,
                              label: styleName(ShareCardStyle.pickerOrder[i]),
                              selected:
                                  ShareCardStyle.pickerOrder[i] == _style,
                              onTap: () => setState(
                                () => _style = ShareCardStyle.pickerOrder[i],
                              ),
                              child: IgnorePointer(
                                child: ShareCardView(
                                  observation: widget.observation,
                                  style: ShareCardStyle.pickerOrder[i],
                                  format: ShareCardFormat.portrait4x5,
                                  surface: _surface,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 14.0),
                  Row(
                    children: [
                      Text(
                        l.shareFormatLabel,
                        style: AppTypography.caption
                            .copyWith(color: theme.textMuted),
                      ),
                      const SizedBox(width: 10.0),
                      _ToggleChip(
                        label: '4:5',
                        selected: _format == ShareCardFormat.portrait4x5,
                        onPressed: () => setState(
                          () => _format = ShareCardFormat.portrait4x5,
                        ),
                      ),
                      const SizedBox(width: 8.0),
                      _ToggleChip(
                        label: '9:16',
                        selected: _format == ShareCardFormat.story9x16,
                        onPressed: () => setState(
                          () => _format = ShareCardFormat.story9x16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10.0),
                  Row(
                    children: [
                      Text(
                        l.shareSurfaceLabel,
                        style: AppTypography.caption
                            .copyWith(color: theme.textMuted),
                      ),
                      const SizedBox(width: 10.0),
                      _ToggleChip(
                        label: l.shareSurfaceLight,
                        selected: _surface == ShareCardSurface.light,
                        onPressed: () =>
                            setState(() => _surface = ShareCardSurface.light),
                      ),
                      const SizedBox(width: 8.0),
                      _ToggleChip(
                        label: l.shareSurfaceDark,
                        selected: _surface == ShareCardSurface.dark,
                        onPressed: () =>
                            setState(() => _surface = ShareCardSurface.dark),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18.0),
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

/// One of the six styles. The live miniature is the hero; selection is a
/// hairline outline plus the ink-filled name — never a loud tick.
class _StyleTile extends StatelessWidget {
  final double width;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  const _StyleTile({
    required this.width,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    final l = AppLocalizations.of(context)!;

    return Semantics(
      button: true,
      selected: selected,
      // One spoken node per tile: role, state, and the Malayalam name. The
      // live preview below is decorative — TalkBack must never read the
      // whole observation six times over.
      excludeSemantics: true,
      label: '${l.shareStyleLabel}: $label',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: SizedBox(
          width: width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: width,
                height: width * 5.0 / 4.0,
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: selected
                          ? theme.accentInk
                          : theme.border,
                      width: selected ? 2.0 : 1.0,
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.sm - 1.5),
                    // Output pixels scaled into ~72 logical px — heavy at
                    // six-up, so raster-cache each miniature once settled.
                    child: RepaintBoundary(
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: SizedBox(
                          width: ShareCardFormat.portrait4x5.width,
                          height: ShareCardFormat.portrait4x5.height,
                          child: child,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6.0),
              Text(
                label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.fade,
                style: AppTypography.caption.copyWith(
                  color: selected ? theme.text : theme.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One of the format/surface choices. Selection rides the ink fill, the
/// same way the theme list marks the surface in use.
///
/// The visual chip stays small and quiet, but the tap target extends to
/// the 44px accessibility minimum via transparent outer padding — the
/// expanded area is part of this chip alone, so neighbours stay out of
/// finger reach of each other.
///
/// The chip is drawn here rather than delegated to [AppButton]: a disabled
/// inner button still owns its gesture arena and swallows taps aimed at
/// this wrapper (regression found on device), so the wrapper owns the one
/// and only handler.
class _ToggleChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onPressed;

  const _ToggleChip({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;

    final fg = selected ? theme.textOnInk : theme.text;
    final box = BoxDecoration(
      color: selected ? theme.inkFill : Colors.transparent,
      border: Border.all(
        color: selected ? theme.inkFill : theme.borderStrong,
        width: 1.0,
      ),
      borderRadius: BorderRadius.circular(AppRadius.pill),
    );

    return Semantics(
      selected: selected,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: Padding(
          // (44 − 32) / 2 on every side of the 32px chip box.
          padding: const EdgeInsets.all(6.0),
          child: Container(
            height: 32.0,
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            decoration: box,
            alignment: Alignment.center,
            child: Text(
              label,
              style: AppTypography.caption.copyWith(color: fg),
            ),
          ),
        ),
      ),
    );
  }
}
