import 'package:flutter/material.dart';
import '../../theme/tokens.dart';
import '../motion/motion_scope.dart';

enum AppTextFieldVariant { boxed, paper }

class AppTextField extends StatefulWidget {
  final String? hintText;
  final TextEditingController? controller;
  final int? maxLines;
  final AppTextFieldVariant variant;
  final ValueChanged<String>? onChanged;
  final bool autofocus;
  final String? semanticLabel;

  const AppTextField({
    super.key,
    this.hintText,
    this.controller,
    this.maxLines = 1,
    this.variant = AppTextFieldVariant.boxed,
    this.onChanged,
    this.autofocus = false,
    this.semanticLabel,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    if (!mounted) return;
    setState(() {
      _isFocused = _focusNode.hasFocus;
    });
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;

    Color bg;
    Border? border;
    TextStyle textStyle;
    TextStyle hintStyle;
    EdgeInsets padding;

    if (widget.variant == AppTextFieldVariant.boxed) {
      bg = theme.surface;
      border = Border.all(
        color: _isFocused ? theme.accentSoft : theme.border,
        width: _isFocused ? 1.5 : 1.0,
      );
      textStyle = AppTypography.body.copyWith(color: theme.text);
      hintStyle = AppTypography.body.copyWith(color: theme.textMuted);
      padding = const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0);
    } else {
      bg = Colors.transparent;
      border = null;
      textStyle = AppTypography.handBody.copyWith(color: theme.text);
      hintStyle = AppTypography.handBody.copyWith(color: theme.textMuted);
      padding = EdgeInsets.zero;
    }

    return Semantics(
      label: widget.semanticLabel ?? widget.hintText,
      textField: true,
      child: AnimatedContainer(
      duration: context.motion(AppMotion.normal),
      curve: AppMotion.standard,
      decoration: BoxDecoration(
        color: bg,
        border: border,
        borderRadius: widget.variant == AppTextFieldVariant.boxed
            ? BorderRadius.circular(AppRadius.sm)
            : null,
        boxShadow: (_isFocused && widget.variant == AppTextFieldVariant.boxed)
            ? [
                BoxShadow(
                  color: theme.focusRing,
                  blurRadius: 0,
                  spreadRadius: 3,
                ),
              ]
            : null,
      ),
      padding: padding,
      child: TextField(
        controller: widget.controller,
        focusNode: _focusNode,
        autofocus: widget.autofocus,
        maxLines: widget.maxLines,
        style: textStyle,
        cursorColor: theme.accent,
        // A pen resting on paper: the cursor fades in and out instead of
        // hard-blinking. (Flutter hardcodes the 500ms blink half-period in
        // EditableText; the spec's slower 850ms interval isn't reachable
        // without forking it — the soft fade is the paper reading of it.)
        cursorOpacityAnimates: true,
        cursorWidth: 1.5,
        onChanged: widget.onChanged,
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: hintStyle,
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.zero,
        ),
      ),
    ),
    );
  }
}
