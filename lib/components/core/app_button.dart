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
  bool _isHovered = false;
  bool _isFocused = false;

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
        bg = isDisabled
            ? theme.border
            : (_isHovered ? theme.inkFillHover : theme.inkFill);
        fg = isDisabled ? theme.textFaint : theme.textOnInk;
        break;
      case AppButtonVariant.outline:
        bg = (!isDisabled && _isHovered)
            ? theme.surfaceQuiet.withValues(alpha: 0.65)
            : Colors.transparent;
        fg = isDisabled ? theme.textFaint : theme.text;
        border = Border.all(
          color: isDisabled ? theme.border : theme.borderStrong,
          width: 1.0,
        );
        break;
      case AppButtonVariant.soft:
        bg = isDisabled
            ? Colors.transparent
            : (_isHovered ? theme.surfaceClay : theme.surfaceQuiet);
        fg = isDisabled ? theme.textFaint : theme.text;
        break;
      case AppButtonVariant.ghost:
        bg = (!isDisabled && _isHovered)
            ? theme.surfaceQuiet.withValues(alpha: 0.65)
            : Colors.transparent;
        fg = isDisabled ? theme.textFaint : theme.textSecondary;
        break;
      case AppButtonVariant.text:
        bg = Colors.transparent;
        fg = isDisabled
            ? theme.textFaint
            : (_isHovered ? theme.text : theme.textSecondary);
        break;
    }

    if (!isDisabled && _isFocused) {
      border = Border.all(color: theme.focusRing, width: 1.5);
    }

    // Determine sizing
    double minHeight;
    EdgeInsets padding;
    TextStyle textStyle;

    switch (widget.size) {
      case AppButtonSize.sm:
        minHeight = 32.0;
        padding = const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0);
        textStyle = AppTypography.caption;
        break;
      case AppButtonSize.md:
        minHeight = 40.0;
        padding = const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0);
        textStyle = AppTypography.label;
        break;
      case AppButtonSize.lg:
        minHeight = 48.0;
        padding = const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0);
        textStyle = AppTypography.body;
        break;
    }

    Widget content = Text(
      widget.label,
      textAlign: TextAlign.center,
      style: textStyle.copyWith(color: fg),
    );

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
          Flexible(child: content),
        ],
      );
    }

    return Semantics(
      button: true,
      enabled: !isDisabled,
      label: widget.label,
      child: FocusableActionDetector(
        enabled: !isDisabled,
        mouseCursor: isDisabled
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
        onShowHoverHighlight: (v) => setState(() => _isHovered = v),
        onShowFocusHighlight: (v) => setState(() => _isFocused = v),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onPressed?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          onTapDown: isDisabled ? null : _handleTapDown,
          onTapUp: isDisabled ? null : _handleTapUp,
          onTapCancel: isDisabled ? null : _handleTapCancel,
          behavior: HitTestBehavior.opaque,
          // Press scale is a tactile direct-manipulation exemption to the
          // fade-over-scale rule — a fingertip pressing ink into paper.
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48.0, minHeight: 48.0),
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
                  constraints: BoxConstraints(minHeight: minHeight),
                  padding: widget.variant == AppButtonVariant.text
                      ? EdgeInsets.zero
                      : padding,
                  decoration: BoxDecoration(
                    color: bg,
                    border: border,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: ExcludeSemantics(
                    child: Center(
                      widthFactor: 1.0,
                      heightFactor: 1.0,
                      child: content,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
