import 'package:flutter/material.dart';
import '../../theme/tokens.dart';
import '../motion/motion_scope.dart';
import 'app_hand_icon.dart';
import 'app_icon.dart';

enum AppIconButtonSize {
  sm, // 38
  md, // 52
  lg, // 60
}

enum AppIconButtonVariant { outline, soft, ghost }

class AppIconButton extends StatefulWidget {
  /// Exactly one of [icon] (the geometric set) or [handIcon] (the hand-drawn
  /// pencil set) is given; the glyph inherits the button's colour either way.
  final AppIconData? icon;
  final AppHandIconData? handIcon;
  final VoidCallback? onPressed;
  final AppIconButtonSize size;
  final AppIconButtonVariant variant;
  final bool isActive;

  const AppIconButton({
    super.key,
    this.icon,
    this.handIcon,
    this.onPressed,
    this.size = AppIconButtonSize.md,
    this.variant = AppIconButtonVariant.outline,
    this.isActive = false,
  }) : assert(
         (icon == null) != (handIcon == null),
         'Provide exactly one of icon or handIcon',
       );

  @override
  State<AppIconButton> createState() => _AppIconButtonState();
}

class _AppIconButtonState extends State<AppIconButton> {
  bool _isPressed = false;

  void _handleTapDown(TapDownDetails details) {
    if (widget.onPressed != null) {
      setState(() => _isPressed = true);
    }
  }

  void _handleTapUp(TapUpDetails details) {
    if (widget.onPressed != null) {
      setState(() => _isPressed = false);
      widget.onPressed!();
    }
  }

  void _handleTapCancel() {
    if (widget.onPressed != null) {
      setState(() => _isPressed = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    final bool isDisabled = widget.onPressed == null;

    double dimension;
    double iconSize;

    switch (widget.size) {
      case AppIconButtonSize.sm:
        dimension = 38.0;
        iconSize = 20.0;
        break;
      case AppIconButtonSize.md:
        dimension = 52.0;
        iconSize = 24.0;
        break;
      case AppIconButtonSize.lg:
        dimension = 60.0;
        iconSize = 28.0;
        break;
    }

    Color bg = Colors.transparent;
    Color fg = isDisabled ? theme.textFaint : theme.textSecondary;
    Border? border;
    bool fillIcon = false;

    switch (widget.variant) {
      case AppIconButtonVariant.outline:
        border = Border.all(
          color: isDisabled ? theme.border : theme.borderStrong,
          width: 1.0,
        );
        break;
      case AppIconButtonVariant.soft:
        bg = theme.surfaceQuiet;
        border = null;
        break;
      case AppIconButtonVariant.ghost:
        bg = Colors.transparent;
        border = null;
        break;
    }

    if (widget.isActive) {
      bg = theme.accentWash;
      fg = theme.accent;
      border = Border.all(color: theme.accentSoft, width: 1.0);
      if (widget.icon == AppIconData.heart ||
          widget.icon == AppIconData.bookmark) {
        fillIcon = true;
      }
    }

    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      behavior: HitTestBehavior.opaque,
      // Press scale is a tactile direct-manipulation exemption to the
      // fade-over-scale rule — a fingertip pressing ink into paper.
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 44.0, minHeight: 44.0),
        child: Center(
          widthFactor: 1.0,
          heightFactor: 1.0,
          child: AnimatedScale(
            scale: _isPressed ? 0.95 : 1.0,
            duration: context.motion(AppMotion.quick),
            curve: AppMotion.linear,
            child: AnimatedContainer(
              duration: context.motion(AppMotion.normal),
              curve: AppMotion.standard,
              width: dimension,
              height: dimension,
              decoration: BoxDecoration(
                color: bg,
                border: border,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              // Hand glyphs get a gentler wobble than their default: at button
              // sizes the full roughness turns open strokes into scribble.
              child: widget.handIcon != null
                  ? AppHandIcon(
                      widget.handIcon!,
                      size: iconSize,
                      color: fg,
                      strokeWidth: 1.75,
                      rough: 1.1,
                      seed: 57,
                    )
                  : AppIcon(widget.icon!, size: iconSize, color: fg, fill: fillIcon),
            ),
          ),
        ),
      ),
    );
  }
}
