import 'package:flutter/material.dart';
import '../../theme/tokens.dart';
import 'aliya_icon.dart';

enum AliyaIconButtonSize {
  sm, // 38
  md, // 52
  lg, // 60
}

enum AliyaIconButtonVariant {
  outline,
  soft,
  ghost,
}

class AliyaIconButton extends StatefulWidget {
  final AliyaIconData icon;
  final VoidCallback? onPressed;
  final AliyaIconButtonSize size;
  final AliyaIconButtonVariant variant;
  final bool isActive;

  const AliyaIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.size = AliyaIconButtonSize.md,
    this.variant = AliyaIconButtonVariant.outline,
    this.isActive = false,
  });

  @override
  State<AliyaIconButton> createState() => _AliyaIconButtonState();
}

class _AliyaIconButtonState extends State<AliyaIconButton> {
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
    final theme = Theme.of(context).aliya;
    final bool isDisabled = widget.onPressed == null;

    double dimension;
    double iconSize;

    switch (widget.size) {
      case AliyaIconButtonSize.sm:
        dimension = 38.0;
        iconSize = 20.0;
        break;
      case AliyaIconButtonSize.md:
        dimension = 52.0;
        iconSize = 24.0;
        break;
      case AliyaIconButtonSize.lg:
        dimension = 60.0;
        iconSize = 28.0;
        break;
    }

    Color bg = Colors.transparent;
    Color fg = isDisabled ? theme.textFaint : theme.textSecondary;
    Border? border;
    bool fillIcon = false;

    switch (widget.variant) {
      case AliyaIconButtonVariant.outline:
        border = Border.all(
          color: isDisabled ? theme.border : theme.borderStrong,
          width: 1.0,
        );
        break;
      case AliyaIconButtonVariant.soft:
        bg = theme.surfaceQuiet;
        border = null;
        break;
      case AliyaIconButtonVariant.ghost:
        bg = Colors.transparent;
        border = null;
        break;
    }

    if (widget.isActive) {
      bg = theme.accentWash;
      fg = theme.accent;
      border = Border.all(color: theme.accentSoft, width: 1.0);
      if (widget.icon == AliyaIconData.heart ||
          widget.icon == AliyaIconData.bookmark) {
        fillIcon = true;
      }
    }

    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: _isPressed ? 0.95 : 1.0,
        duration: AliyaMotion.durFast,
        curve: AliyaMotion.easeOut,
        child: AnimatedContainer(
          duration: AliyaMotion.dur,
          curve: AliyaMotion.easeOut,
          width: dimension,
          height: dimension,
          decoration: BoxDecoration(
            color: bg,
            border: border,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: AliyaIcon(
            widget.icon,
            size: iconSize,
            color: fg,
            fill: fillIcon,
          ),
        ),
      ),
    );
  }
}
