import 'package:flutter/material.dart';
import '../../theme/tokens.dart';

enum AliyaCardVariant {
  raised,
  quiet,
  outline,
  clay,
}

class AliyaCard extends StatelessWidget {
  final Widget child;
  final AliyaCardVariant variant;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  const AliyaCard({
    super.key,
    required this.child,
    this.variant = AliyaCardVariant.raised,
    this.padding,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).aliya;

    Color bg;
    Border? border;
    List<BoxShadow>? boxShadow;

    switch (variant) {
      case AliyaCardVariant.raised:
        bg = theme.surface;
        border = Border.all(color: theme.hairline, width: 1.0);
        boxShadow = AliyaShadows.card;
        break;
      case AliyaCardVariant.quiet:
        bg = theme.surfaceQuiet;
        border = Border.all(color: theme.hairline, width: 1.0);
        boxShadow = AliyaShadows.none;
        break;
      case AliyaCardVariant.outline:
        bg = Colors.transparent;
        border = Border.all(color: theme.border, width: 1.0);
        boxShadow = AliyaShadows.none;
        break;
      case AliyaCardVariant.clay:
        bg = theme.surfaceClay;
        border = Border.all(color: theme.hairline, width: 1.0);
        boxShadow = AliyaShadows.soft;
        break;
    }

    Widget content = AnimatedContainer(
      duration: AliyaMotion.dur,
      curve: AliyaMotion.easeOut,
      padding: padding ?? const EdgeInsets.all(AliyaSpacing.gutter),
      decoration: BoxDecoration(
        color: bg,
        border: border,
        borderRadius: BorderRadius.circular(AliyaRadius.lg),
        boxShadow: boxShadow,
      ),
      child: child,
    );

    if (onTap != null) {
      content = GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: content,
      );
    }

    return content;
  }
}
