import 'dart:async';

import 'package:flutter/material.dart';
import '../../theme/tokens.dart';
import '../core/app_hand_icon.dart';
import '../patterns/hand_underline.dart';
import 'motion_scope.dart';

/// A margin note — Changayi's replacement for the Material SnackBar.
///
/// A quiet line of handwriting appears above the bottom navigation: no
/// background, no shadow, no card, no slide. It fades in
/// ([AppMotion.reading]), rests, and fades out ([AppMotion.slow]). An
/// optional action renders as a second margin annotation (accent ink with a
/// hand underline), not a button.
///
/// Only one note exists at a time — a new one replaces the current
/// immediately, like writing over a pencil mark.
void showMarginNote(
  BuildContext context, {
  required String text,
  AppHandIconData? icon,
  String? actionLabel,
  VoidCallback? onAction,
  Duration holdFor = AppMotion.noteHold,
}) {
  _MarginNote.show(
    context,
    text: text,
    icon: icon,
    actionLabel: actionLabel,
    onAction: onAction,
    holdFor: holdFor,
  );
}

class _MarginNote {
  static OverlayEntry? _entry;

  static void show(
    BuildContext context, {
    required String text,
    AppHandIconData? icon,
    String? actionLabel,
    VoidCallback? onAction,
    required Duration holdFor,
  }) {
    // Never two margin notes: the previous one vanishes as the new
    // one is written.
    final prev = _entry;
    _entry = null;
    if (prev != null && prev.mounted) prev.remove();

    final entry = OverlayEntry(
      builder: (context) => _MarginNoteBody(
        text: text,
        icon: icon,
        actionLabel: actionLabel,
        onAction: onAction,
        holdFor: holdFor,
        onDismissed: _dismiss,
      ),
    );
    _entry = entry;
    Overlay.of(context, rootOverlay: true).insert(entry);
  }

  static void _dismiss() {
    final current = _entry;
    _entry = null;
    if (current != null && current.mounted) current.remove();
  }
}

class _MarginNoteBody extends StatefulWidget {
  final String text;
  final AppHandIconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Duration holdFor;
  final VoidCallback onDismissed;

  const _MarginNoteBody({
    required this.text,
    required this.icon,
    required this.actionLabel,
    required this.onAction,
    required this.holdFor,
    required this.onDismissed,
  });

  @override
  State<_MarginNoteBody> createState() => _MarginNoteBodyState();
}

class _MarginNoteBodyState extends State<_MarginNoteBody>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade;
  Timer? _holdTimer;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _fade = AnimationController(vsync: this);
    // Durations resolve in didChangeDependencies where MediaQuery exists.
    WidgetsBinding.instance.addPostFrameCallback((_) => _enter());
  }

  void _enter() {
    if (!mounted) return;
    _fade.duration = context.motion(AppMotion.reading);
    _fade.forward();
    _holdTimer = Timer(widget.holdFor, _leave);
  }

  void _leave() {
    if (!mounted || _leaving) return;
    _leaving = true;
    _fade.duration = context.motion(AppMotion.slow);
    _fade.reverse().whenComplete(() {
      if (mounted) widget.onDismissed();
    });
  }

  void _act() {
    widget.onAction?.call();
    _holdTimer?.cancel();
    _leave();
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    final noteStyle = AppTypography.handBody.copyWith(
      color: theme.textSecondary,
      fontSize: 15.0,
    );

    return Positioned(
      left: AppSpacing.gutter,
      right: AppSpacing.gutter,
      // Rests just above the tab bar — a note in the page's margin.
      bottom: AppSpacing.tabBarHeight + bottomInset + AppSpacing.s3,
      child: IgnorePointer(
        ignoring: widget.actionLabel == null,
        child: FadeTransition(
          opacity: _fade.drive(
            CurveTween(
              // Linear on the way out — a fade that must not "arrive".
              curve: _leaving ? AppMotion.linear : AppMotion.standard,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                AppHandIcon(
                  widget.icon!,
                  size: 14.0,
                  color: theme.textMuted,
                  seed: 7,
                ),
                const SizedBox(width: 7.0),
              ],
              Flexible(
                child: Text(
                  widget.text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: noteStyle,
                ),
              ),
              if (widget.actionLabel != null) ...[
                const SizedBox(width: 14.0),
                GestureDetector(
                  onTap: _act,
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.actionLabel!,
                        style: noteStyle.copyWith(color: theme.accent),
                      ),
                      HandUnderline(
                        width: 32.0,
                        height: 6.0,
                        color: theme.accent,
                        strokeWidth: 1.6,
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
