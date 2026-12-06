import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:changayi/l10n/app_localizations.dart';

import '../../models/observation.dart';
import '../../share_card/domain/share_card_format.dart';
import '../../share_card/domain/share_card_spec.dart';
import '../../share_card/domain/share_card_style.dart';
import '../../share_card/rendering/share_card_view.dart';
import '../../theme/layout_tokens.dart';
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

    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final isTablet = AppLayout.isRailShell(context);
    final isWideStudio = AppLayout.isExpandedWindow(context) &&
        size.height >= 480.0 &&
        textScale <= 1.5;
    final isShortHeight =
        AppLayout.isCompactHeight(size.height, textScale: textScale);

    final double sheetWidth = isWideStudio
        ? math.min(size.width - 64.0, 820.0)
        : (isTablet ? math.min(size.width - 32.0, 540.0) : double.infinity);

    String styleName(ShareCardStyle s) => switch (s) {
          ShareCardStyle.shantham => l.styleShantham,
          ShareCardStyle.thaal => l.styleThaal,
          ShareCardStyle.kurippu => l.styleKurippu,
          ShareCardStyle.idavela => l.styleIdavela,
          ShareCardStyle.ozhukku => l.styleOzhukku,
          ShareCardStyle.ormma => l.styleOrmma,
        };

    Widget buildLivePreview({required double maxHeight}) {
      return ExcludeSemantics(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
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
      );
    }

    Widget buildStyleTile(ShareCardStyle style, double tileWidth) {
      return _StyleTile(
        width: tileWidth,
        label: styleName(style),
        selected: style == _style,
        onTap: () => setState(() => _style = style),
        child: IgnorePointer(
          child: ShareCardView(
            observation: widget.observation,
            style: style,
            format: ShareCardFormat.portrait4x5,
            surface: _surface,
          ),
        ),
      );
    }

    Widget buildFormatAndSurfaceControls({bool compact = false}) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8.0,
            runSpacing: 4.0,
            children: [
              Text(
                l.shareFormatLabel,
                style: AppTypography.caption.copyWith(color: theme.textMuted),
              ),
              _ToggleChip(
                label: '4:5',
                selected: _format == ShareCardFormat.portrait4x5,
                onPressed: () =>
                    setState(() => _format = ShareCardFormat.portrait4x5),
              ),
              _ToggleChip(
                label: '9:16',
                selected: _format == ShareCardFormat.story9x16,
                onPressed: () =>
                    setState(() => _format = ShareCardFormat.story9x16),
              ),
            ],
          ),
          SizedBox(height: compact ? 6.0 : 10.0),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8.0,
            runSpacing: 4.0,
            children: [
              Text(
                l.shareSurfaceLabel,
                style: AppTypography.caption.copyWith(color: theme.textMuted),
              ),
              _ToggleChip(
                label: l.shareSurfaceLight,
                selected: _surface == ShareCardSurface.light,
                onPressed: () =>
                    setState(() => _surface = ShareCardSurface.light),
              ),
              _ToggleChip(
                label: l.shareSurfaceDark,
                selected: _surface == ShareCardSurface.dark,
                onPressed: () =>
                    setState(() => _surface = ShareCardSurface.dark),
              ),
            ],
          ),
        ],
      );
    }

    Widget buildActionRow() {
      return Align(
        alignment: Alignment.centerRight,
        child: Wrap(
          alignment: WrapAlignment.end,
          spacing: 10.0,
          runSpacing: 8.0,
          children: [
            // The words on their own, for a thread that wants text.
            AppButton(
              label: l.actionCopyText,
              variant: AppButtonVariant.ghost,
              size: AppButtonSize.md,
              onPressed: () => _choose(_ShareAction.copy),
            ),
            AppButton(
              label: l.actionShareStone,
              variant: AppButtonVariant.ink,
              size: AppButtonSize.md,
              onPressed: () => _choose(_ShareAction.image),
            ),
          ],
        ),
      );
    }

    Widget buildCompactControls({bool compact = false}) {
      return Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          compact ? 8.0 : 14.0,
          AppSpacing.gutter,
          compact ? 14.0 : AppSpacing.s6,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              header: true,
              child: Text(
                l.shareStyleLabel,
                style: AppTypography.caption.copyWith(color: theme.textMuted),
              ),
            ),
            SizedBox(height: compact ? 6.0 : 8.0),

            // Six live previews in a horizontal strip so every 4:5 card
            // stays true to aspect and fits comfortably inside 540dp tablet.
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0;
                      i < ShareCardStyle.pickerOrder.length;
                      i++) ...[
                    if (i > 0) const SizedBox(width: 10.0),
                    buildStyleTile(ShareCardStyle.pickerOrder[i], 72.0),
                  ],
                ],
              ),
            ),

            SizedBox(height: compact ? 10.0 : 14.0),
            buildFormatAndSurfaceControls(compact: compact),
            SizedBox(height: compact ? 12.0 : 18.0),
            buildActionRow(),
          ],
        ),
      );
    }

    Widget buildWideStudioBody() {
      return Flexible(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  8.0,
                  20.0,
                  AppSpacing.s6,
                ),
                child: buildLivePreview(maxHeight: size.height * 0.68),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 8.0, bottom: 24.0),
              child: Container(width: 1.0, color: theme.hairline),
            ),
            Expanded(
              flex: 6,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  24.0,
                  8.0,
                  AppSpacing.gutter,
                  AppSpacing.s6,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        l.shareStyleLabel,
                        style: AppTypography.caption.copyWith(
                          color: theme.textMuted,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10.0),
                    LayoutBuilder(
                      builder: (context, styleConstraints) {
                        final tileW =
                            ((styleConstraints.maxWidth - 24.0) / 3.0)
                                .clamp(72.0, 96.0);
                        return Wrap(
                          spacing: 12.0,
                          runSpacing: 12.0,
                          children: [
                            for (final s in ShareCardStyle.pickerOrder)
                              buildStyleTile(s, tileW),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 18.0),
                    buildFormatAndSurfaceControls(),
                    const SizedBox(height: 22.0),
                    buildActionRow(),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: isShortHeight
            ? math.max(size.height * (isTablet ? 0.88 : 0.92), size.height - 24.0)
            : size.height * (isTablet ? 0.88 : 0.92),
        maxWidth: sheetWidth,
      ),
      child: Container(
        width: sheetWidth,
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
              child: AppIconButton(
                handIcon: AppHandIconData.x,
                size: AppIconButtonSize.sm,
                variant: AppIconButtonVariant.ghost,
                semanticLabel: l.actionClose,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
            if (isWideStudio)
              buildWideStudioBody()
            else if (isShortHeight)
              // When vertical room is tight (split-screen / short landscape),
              // scroll the preview and controls together so nothing overflows.
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.gutter,
                        ),
                        child: buildLivePreview(
                          maxHeight: size.height * (textScale > 1.5 ? 0.14 : 0.30),
                        ),
                      ),
                      buildCompactControls(compact: true),
                    ],
                  ),
                ),
              )
            else ...[
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.gutter,
                  ),
                  child: buildLivePreview(maxHeight: size.height * 0.36),
                ),
              ),
              buildCompactControls(),
            ],
          ],
        ),
      ),
    );
  }
}

/// One of the six styles. The live miniature is the hero; selection is a
/// hairline outline plus the ink-filled name — never a loud tick.
class _StyleTile extends StatefulWidget {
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
  State<_StyleTile> createState() => _StyleTileState();
}

class _StyleTileState extends State<_StyleTile> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    final l = AppLocalizations.of(context)!;

    return Semantics(
      button: true,
      selected: widget.selected,
      // One spoken node per tile: role, state, and the Malayalam name. The
      // live preview below is decorative — TalkBack must never read the
      // whole observation six times over.
      excludeSemantics: true,
      label: '${l.shareStyleLabel}: ${widget.label}',
      onTap: widget.onTap,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap();
              return null;
            },
          ),
        },
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: SizedBox(
            width: widget.width,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: widget.width,
                  height: widget.width * 5.0 / 4.0,
                  child: Container(
                    foregroundDecoration: BoxDecoration(
                      border: Border.all(
                        color: _focused
                            ? theme.focusRing
                            : (widget.selected
                                ? theme.accentInk
                                : theme.border),
                        width: (_focused || widget.selected) ? 2.0 : 1.0,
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
                            child: widget.child,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6.0),
                Text(
                  widget.label,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: widget.selected ? theme.text : theme.textMuted,
                  ),
                ),
              ],
            ),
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
/// the 48px Android touch minimum via transparent outer padding — the
/// expanded area is part of this chip alone, so neighbours stay out of
/// finger reach of each other.
class _ToggleChip extends StatefulWidget {
  final String label;
  final bool selected;
  final VoidCallback onPressed;

  const _ToggleChip({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  @override
  State<_ToggleChip> createState() => _ToggleChipState();
}

class _ToggleChipState extends State<_ToggleChip> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;

    final fg = widget.selected ? theme.textOnInk : theme.text;
    final box = BoxDecoration(
      color: widget.selected ? theme.inkFill : Colors.transparent,
      border: Border.all(
        color: _focused
            ? theme.focusRing
            : (widget.selected ? theme.inkFill : theme.borderStrong),
        width: _focused ? 2.0 : 1.0,
      ),
      borderRadius: BorderRadius.circular(AppRadius.pill),
    );

    return Semantics(
      selected: widget.selected,
      button: true,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onPressed();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onPressed,
          child: Padding(
            // Expands the visual 32px chip to >= 48dp touch height.
            padding:
                const EdgeInsets.symmetric(horizontal: 6.0, vertical: 8.0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 36.0, minHeight: 32.0),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12.0,
                  vertical: 4.0,
                ),
                decoration: box,
                alignment: Alignment.center,
                child: Text(
                  widget.label,
                  style: AppTypography.caption.copyWith(color: fg),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
