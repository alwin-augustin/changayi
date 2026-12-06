import 'package:flutter/material.dart';
import 'package:changayi/l10n/app_localizations.dart';
import '../../theme/tokens.dart';
import '../core/app_hand_icon.dart';
import '../motion/settle.dart';

/// Two crude, hand-drawn quick actions under the observation: keep (bookmark)
/// and share (send). Ported from the `Action` row in `TodayScreen.jsx`.
///
/// Saving doesn't animate the bookmark — the label quietly settles from
/// സൂക്ഷിക്കൂ to സൂക്ഷിച്ചു and the glyph fills. The moment itself belongs
/// to the stone drifting into the cairn (see stone_drift.dart).
class ActionBar extends StatelessWidget {
  final VoidCallback onShare;
  final VoidCallback onBookmark;
  final VoidCallback? onNote;
  final bool isBookmarked;

  /// Anchors the bookmark glyph so the save-a-stone drift can start
  /// from it.
  final GlobalKey? bookmarkKey;

  const ActionBar({
    super.key,
    required this.onShare,
    required this.onBookmark,
    this.onNote,
    this.isBookmarked = false,
    this.bookmarkKey,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 10.0,
      runSpacing: 6.0,
      children: [
        _Action(
          icon: AppHandIconData.bookmark,
          iconKey: bookmarkKey,
          label: isBookmarked ? l.actionSavedStone : l.actionSaveStone,
          active: isBookmarked,
          fill: isBookmarked,
          toggleable: true,
          onTap: onBookmark,
        ),
        if (onNote != null)
          _Action(
            icon: AppHandIconData.book,
            label: l.actionAddNote,
            onTap: onNote!,
          ),
        _Action(
          icon: AppHandIconData.send,
          label: l.actionShareStone,
          onTap: onShare,
        ),
      ],
    );
  }
}

class _Action extends StatefulWidget {
  final AppHandIconData icon;
  final String label;
  final bool active;
  final bool fill;
  final bool toggleable;
  final VoidCallback onTap;
  final GlobalKey? iconKey;

  const _Action({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
    this.fill = false,
    this.toggleable = false,
    this.iconKey,
  });

  @override
  State<_Action> createState() => _ActionState();
}

class _ActionState extends State<_Action> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    final color = (widget.active || _hovered) ? theme.accentInk : theme.text;

    Widget glyph = AppHandIcon(
      widget.icon,
      size: 28.0,
      color: color,
      fill: widget.fill && widget.active,
      // The wobble seed is held constant across states — changing it would
      // redraw the glyph as a different hand-drawn shape, a visible pop.
      seed: 6,
    );
    if (widget.iconKey != null) {
      glyph = KeyedSubtree(key: widget.iconKey, child: glyph);
    }

    return Semantics(
      button: true,
      selected: widget.toggleable ? widget.active : null,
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
            constraints: const BoxConstraints(minWidth: 68.0, minHeight: 48.0),
            child: Container(
              decoration: BoxDecoration(
                color: _hovered
                    ? theme.surfaceQuiet.withValues(alpha: 0.6)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: _focused
                    ? Border.all(color: theme.focusRing, width: 2.0)
                    : null,
              ),
              padding:
                  const EdgeInsets.symmetric(horizontal: 14.0, vertical: 6.0),
              child: ExcludeSemantics(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    glyph,
                    const SizedBox(height: 8.0),
                    // Settle — the label quietly becomes the saved state.
                    Settle<String>(
                      value: widget.label,
                      alignment: Alignment.center,
                      child: Text(
                        widget.label,
                        style: AppTypography.caption.copyWith(
                          color: widget.active
                              ? theme.accentInk
                              : theme.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
