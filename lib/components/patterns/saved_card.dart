import 'package:flutter/material.dart';
import 'package:changayi/l10n/app_localizations.dart';
import '../../models/observation.dart';
import '../../state/app_state.dart';
import '../../theme/tokens.dart';
import '../../utils/ml_date.dart';
import '../core/app_card.dart';
import '../core/app_hand_icon.dart';
import '../core/app_icon.dart';
import 'handwritten_text.dart';
import 'share_sheet.dart';

/// A saved stone (കല്ല്) in the Kallukal collection — the observation in
/// quiet body type with a clay heart below. No illustration.
/// Tap the body to read the full observation in a sheet; the small trash glyph
/// removes the stone with an undo margin note.
class SavedCard extends StatelessWidget {
  final Observation observation;

  /// The date the stone was kept, shown on this card only. It is deliberately
  /// not carried onto the shared slip: a stone saved in March, shared in
  /// August, would print whichever date happened to be at hand.
  final DateTime? shareDate;

  /// Stable seed for this card's hand — its border, its writing and the grain
  /// of its shared slip. Falls back to the observation text.
  final Object? shareSeed;

  final VoidCallback? onDelete;
  final VoidCallback? onTap;
  final bool selected;

  const SavedCard({
    super.key,
    required this.observation,
    this.shareDate,
    this.shareSeed,
    this.onDelete,
    this.onTap,
    this.selected = false,
  });

  String get text => observation.content;

  /// The share sheet previews the card and captures it only when the reader
  /// commits — mounting a ShareCardView per list card would rasterise
  /// thousands of grain speckles for images nobody is looking at.
  void _share(BuildContext context) {
    final analytics = AppStateProvider.of(context).analytics;
    analytics.shareStarted(
      category: observation.category,
      date: observation.publishDate.isNotEmpty
          ? observation.publishDate
          : observation.id,
    );
    showShareSheet(
      context: context,
      observation: observation,
      seed: shareSeed ?? text,
      analytics: analytics,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    final l = AppLocalizations.of(context);

    Widget bodyContent = Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20.0, 18.0, 20.0, 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top text clears the two 48dp share/delete targets top-right,
          // while the footer row spans the full card width.
          Padding(
            padding: const EdgeInsets.only(right: 100.0),
            child: HandwrittenText(
              text: text,
              seed: shareSeed ?? text,
              rotate: false,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.hand(
                fontSize: 17.0,
                height: 1.6,
              ).copyWith(color: theme.text),
            ),
          ),
          const SizedBox(height: 14.0),
          Row(
            children: [
              AppIcon(
                AppIconData.heart,
                size: 14.0,
                color: theme.accentInk,
                fill: true,
              ),
              if (shareDate != null) ...[
                const SizedBox(width: 10.0),
                Expanded(
                  child: Text(
                    formatMlDate(shareDate!),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        AppTypography.caption.copyWith(color: theme.textMuted),
                  ),
                ),
              ] else
                const Spacer(),
              const SizedBox(width: 8.0),
              Flexible(
                flex: 0,
                child: Text(
                  '— ചങ്ങായി',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(color: theme.textMuted),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (onTap != null) {
      bodyContent = Semantics(
        button: true,
        selected: selected,
        child: FocusableActionDetector(
          mouseCursor: SystemMouseCursors.click,
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                onTap?.call();
                return null;
              },
            ),
          },
          child: GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: bodyContent,
          ),
        ),
      );
    }

    return AppCard(
      variant: selected ? AppCardVariant.clay : AppCardVariant.raised,
      padding: EdgeInsets.zero,
      selected: selected,
      // Same seed as the handwriting, so this card's border is its own.
      seed: shareSeed ?? text,
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        child: Stack(
          children: [
            bodyContent,
            Positioned(
              top: 4.0,
              right: 4.0,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _GhostTap(
                    label: l?.actionShareStone ?? 'പങ്കിടുക',
                    onTap: () => _share(context),
                    child: AppHandIcon(
                      AppHandIconData.share,
                      size: 18.0,
                      color: theme.textSecondary,
                      rough: 1.1,
                      seed: 57,
                    ),
                  ),
                  if (onDelete != null)
                    _GhostTap(
                      label: l?.actionDelete ?? 'നീക്കം ചെയ്യുക',
                      onTap: onDelete!,
                      child: AppHandIcon(
                        AppHandIconData.trash,
                        size: 18.0,
                        color: theme.textSecondary,
                        rough: 1.1,
                        seed: 57,
                      ),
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

class _GhostTap extends StatefulWidget {
  final String label;
  final Widget child;
  final VoidCallback onTap;
  const _GhostTap({
    required this.label,
    required this.child,
    required this.onTap,
  });

  @override
  State<_GhostTap> createState() => _GhostTapState();
}

class _GhostTapState extends State<_GhostTap> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    return Semantics(
      button: true,
      label: widget.label,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (v) => setState(() => _hovered = v),
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          onTap: widget.onTap,
          behavior: HitTestBehavior.opaque,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48.0, minHeight: 48.0),
            child: Container(
              decoration: BoxDecoration(
                color: _hovered
                    ? theme.surfaceQuiet.withValues(alpha: 0.7)
                    : Colors.transparent,
                shape: BoxShape.circle,
                border: _focused
                    ? Border.all(color: theme.focusRing, width: 2.0)
                    : null,
              ),
              child: Center(child: widget.child),
            ),
          ),
        ),
      ),
    );
  }
}
