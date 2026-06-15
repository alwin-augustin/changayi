import 'package:flutter/material.dart';
import '../../theme/tokens.dart';

enum AliyaBadgeTone {
  neutral,
  clay,
  outline,
  ink,
}

class AliyaBadge extends StatelessWidget {
  final String label;
  final AliyaBadgeTone tone;
  final Widget? icon;

  const AliyaBadge({
    super.key,
    required this.label,
    this.tone = AliyaBadgeTone.neutral,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).aliya;

    Color bg;
    Color fg;
    Border? border;

    switch (tone) {
      case AliyaBadgeTone.neutral:
        bg = theme.surfaceQuiet;
        fg = theme.textSecondary;
        break;
      case AliyaBadgeTone.clay:
        bg = theme.accentWash;
        fg = theme.accent;
        border = Border.all(color: theme.accentSoft, width: 1.0);
        break;
      case AliyaBadgeTone.outline:
        bg = Colors.transparent;
        fg = theme.textSecondary;
        border = Border.all(color: theme.border, width: 1.0);
        break;
      case AliyaBadgeTone.ink:
        bg = theme.inkFill;
        fg = theme.textOnInk;
        break;
    }

    Widget content = Text(
      label,
      style: AliyaTypography.micro.copyWith(color: fg, letterSpacing: 0.04),
    );

    if (icon != null) {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconTheme(
            data: IconThemeData(color: fg, size: 12),
            child: icon!,
          ),
          const SizedBox(width: 4),
          content,
        ],
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
      decoration: BoxDecoration(
        color: bg,
        border: border,
        borderRadius: BorderRadius.circular(AliyaRadius.pill),
      ),
      child: content,
    );
  }
}
