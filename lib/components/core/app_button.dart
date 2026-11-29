import 'package:flutter/material.dart';
import '../../theme/tokens.dart';
import '../motion/motion_scope.dart';

enum AppButtonVariant { outline, ink, soft, ghost, text }

enum AppButtonSize { sm, md, lg }

class AppButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final Widget? icon;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.outline,
    this.size = AppButtonSize.md,
    this.icon,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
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

    // Determine colors based on variant
    Color bg;
    Color fg;
    Border? border;

    switch (widget.variant) {
      case AppButtonVariant.ink:
        bg = isDisabled ? theme.border : theme.inkFill;
        fg = isDisabled ? theme.textFaint : theme.textOnInk;
        break;
      case AppButtonVariant.outline:
        bg = Colors.transparent;
        fg = isDisabled ? theme.textFaint : theme.text;
        border = Border.all(
          color: isDisabled ? theme.border : theme.borderStrong,
          width: 1.0,
        );
        break;
      case AppButtonVariant.soft:
        bg = isDisabled ? Colors.transparent : theme.surfaceQuiet;
        fg = isDisabled ? theme.textFaint : theme.text;
        break;
      case AppButtonVariant.ghost:
        bg = Colors.transparent;
        fg = isDisabled ? theme.textFaint : theme.textSecondary;
        break;
      case AppButtonVariant.text:
        bg = Colors.transparent;
        fg = isDisabled ? theme.textFaint : theme.textSecondary;
        break;
    }

    // Determine sizing
    double height;
    EdgeInsets padding;
    TextStyle textStyle;

    switch (widget.size) {
      case AppButtonSize.sm:
        height = 32.0;
        padding = const EdgeInsets.symmetric(horizontal: 12.0);
        textStyle = AppTypography.caption;
        break;
      case AppButtonSize.md:
        height = 40.0;
        padding = const EdgeInsets.symmetric(horizontal: 16.0);
        textStyle = AppTypography.label;
        break;
      case AppButtonSize.lg:
        height = 48.0;
        padding = const EdgeInsets.symmetric(horizontal: 24.0);
        textStyle = AppTypography.body;
        break;
    }

    Widget content = Text(widget.label, style: textStyle.copyWith(color: fg));

    if (widget.icon != null) {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconTheme(
            data: IconThemeData(
              color: fg,
              size: widget.size == AppButtonSize.sm ? 16 : 20,
            ),
            child: widget.icon!,
          ),
          const SizedBox(width: 8),
          content,
        ],
      );
    }

    return Semantics(
      button: true,
      enabled: !isDisabled,
      label: widget.label,
      child: GestureDetector(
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
              scale: _isPressed ? 0.97 : 1.0,
              duration: context.motion(AppMotion.quick),
              curve: AppMotion.linear,
              child: AnimatedContainer(
                duration: context.motion(AppMotion.normal),
                curve: AppMotion.standard,
                height: height,
                padding: widget.variant == AppButtonVariant.text
                    ? EdgeInsets.zero
                    : padding,
                decoration: BoxDecoration(
                  color: bg,
                  border: border,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                alignment: Alignment.center,
                child: ExcludeSemantics(child: content),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
