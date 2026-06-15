import 'package:flutter/material.dart';
import '../../theme/tokens.dart';

enum AliyaButtonVariant {
  outline,
  ink,
  soft,
  ghost,
  text,
}

enum AliyaButtonSize {
  sm,
  md,
  lg,
}

class AliyaButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final AliyaButtonVariant variant;
  final AliyaButtonSize size;
  final Widget? icon;

  const AliyaButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AliyaButtonVariant.outline,
    this.size = AliyaButtonSize.md,
    this.icon,
  });

  @override
  State<AliyaButton> createState() => _AliyaButtonState();
}

class _AliyaButtonState extends State<AliyaButton> {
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

    // Determine colors based on variant
    Color bg;
    Color fg;
    Border? border;

    switch (widget.variant) {
      case AliyaButtonVariant.ink:
        bg = isDisabled ? theme.border : theme.inkFill;
        fg = isDisabled ? theme.textFaint : theme.textOnInk;
        break;
      case AliyaButtonVariant.outline:
        bg = Colors.transparent;
        fg = isDisabled ? theme.textFaint : theme.text;
        border = Border.all(
          color: isDisabled ? theme.border : theme.borderStrong,
          width: 1.0,
        );
        break;
      case AliyaButtonVariant.soft:
        bg = isDisabled ? Colors.transparent : theme.surfaceQuiet;
        fg = isDisabled ? theme.textFaint : theme.text;
        break;
      case AliyaButtonVariant.ghost:
        bg = Colors.transparent;
        fg = isDisabled ? theme.textFaint : theme.textSecondary;
        break;
      case AliyaButtonVariant.text:
        bg = Colors.transparent;
        fg = isDisabled ? theme.textFaint : theme.textSecondary;
        break;
    }

    // Determine sizing
    double height;
    EdgeInsets padding;
    TextStyle textStyle;

    switch (widget.size) {
      case AliyaButtonSize.sm:
        height = 32.0;
        padding = const EdgeInsets.symmetric(horizontal: 12.0);
        textStyle = AliyaTypography.caption;
        break;
      case AliyaButtonSize.md:
        height = 40.0;
        padding = const EdgeInsets.symmetric(horizontal: 16.0);
        textStyle = AliyaTypography.label.copyWith(fontWeight: FontWeight.w600);
        break;
      case AliyaButtonSize.lg:
        height = 48.0;
        padding = const EdgeInsets.symmetric(horizontal: 24.0);
        textStyle = AliyaTypography.body.copyWith(fontWeight: FontWeight.w600);
        break;
    }

    Widget content = Text(
      widget.label,
      style: textStyle.copyWith(color: fg),
    );

    if (widget.icon != null) {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconTheme(
            data: IconThemeData(color: fg, size: widget.size == AliyaButtonSize.sm ? 16 : 20),
            child: widget.icon!,
          ),
          const SizedBox(width: 8),
          content,
        ],
      );
    }

    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: _isPressed ? 0.97 : 1.0,
        duration: AliyaMotion.durFast,
        curve: AliyaMotion.easeOut,
        child: AnimatedContainer(
          duration: AliyaMotion.dur,
          curve: AliyaMotion.easeOut,
          height: height,
          padding: widget.variant == AliyaButtonVariant.text ? EdgeInsets.zero : padding,
          decoration: BoxDecoration(
            color: bg,
            border: border,
            borderRadius: BorderRadius.circular(AliyaRadius.pill),
          ),
          alignment: Alignment.center,
          child: content,
        ),
      ),
    );
  }
}
