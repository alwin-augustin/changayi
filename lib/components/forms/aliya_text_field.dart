import 'package:flutter/material.dart';
import '../../theme/tokens.dart';

enum AliyaTextFieldVariant {
  boxed,
  paper,
}

class AliyaTextField extends StatefulWidget {
  final String? hintText;
  final TextEditingController? controller;
  final int? maxLines;
  final AliyaTextFieldVariant variant;
  final ValueChanged<String>? onChanged;

  const AliyaTextField({
    super.key,
    this.hintText,
    this.controller,
    this.maxLines = 1,
    this.variant = AliyaTextFieldVariant.boxed,
    this.onChanged,
  });

  @override
  State<AliyaTextField> createState() => _AliyaTextFieldState();
}

class _AliyaTextFieldState extends State<AliyaTextField> {
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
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
    final theme = Theme.of(context).aliya;

    Color bg;
    Border? border;
    TextStyle textStyle;
    TextStyle hintStyle;
    EdgeInsets padding;

    if (widget.variant == AliyaTextFieldVariant.boxed) {
      bg = theme.surface;
      border = Border.all(
        color: _isFocused ? theme.accentSoft : theme.border,
        width: _isFocused ? 1.5 : 1.0,
      );
      textStyle = AliyaTypography.body.copyWith(color: theme.text);
      hintStyle = AliyaTypography.body.copyWith(color: theme.textFaint);
      padding = const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0);
    } else {
      bg = Colors.transparent;
      border = null;
      textStyle = AliyaTypography.handBody.copyWith(color: theme.text);
      hintStyle = AliyaTypography.handBody.copyWith(color: theme.textFaint);
      padding = EdgeInsets.zero;
    }

    return AnimatedContainer(
      duration: AliyaMotion.durFast,
      curve: AliyaMotion.easeOut,
      decoration: BoxDecoration(
        color: bg,
        border: border,
        borderRadius: widget.variant == AliyaTextFieldVariant.boxed
            ? BorderRadius.circular(AliyaRadius.sm)
            : null,
        boxShadow: (_isFocused && widget.variant == AliyaTextFieldVariant.boxed)
            ? [BoxShadow(color: theme.focusRing, blurRadius: 0, spreadRadius: 3)]
            : null,
      ),
      padding: padding,
      child: TextField(
        controller: widget.controller,
        focusNode: _focusNode,
        maxLines: widget.maxLines,
        style: textStyle,
        cursorColor: theme.accent,
        onChanged: widget.onChanged,
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: hintStyle,
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }
}
