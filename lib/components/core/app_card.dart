import 'package:flutter/material.dart';
import '../../theme/tokens.dart';
import '../motion/motion_scope.dart';

enum AppCardVariant { raised, quiet, outline, clay }

class AppCard extends StatelessWidget {
  final Widget child;
  final AppCardVariant variant;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  const AppCard({
    super.key,
    required this.child,
    this.variant = AppCardVariant.raised,
    this.padding,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;

    Color bg;
    Border? border;
    List<BoxShadow>? boxShadow;

    switch (variant) {
      case AppCardVariant.raised:
        bg = theme.surface;
        border = Border.all(color: theme.hairline, width: 1.0);
        boxShadow = AppShadows.card;
        break;
      case AppCardVariant.quiet:
        bg = theme.surfaceQuiet;
        border = Border.all(color: theme.hairline, width: 1.0);
        boxShadow = AppShadows.none;
        break;
      case AppCardVariant.outline:
        bg = Colors.transparent;
        border = Border.all(color: theme.border, width: 1.0);
        boxShadow = AppShadows.none;
        break;
      case AppCardVariant.clay:
        bg = theme.surfaceClay;
        border = Border.all(color: theme.hairline, width: 1.0);
        boxShadow = AppShadows.soft;
        break;
    }

    Widget content = AnimatedContainer(
      duration: context.motion(AppMotion.normal),
      curve: AppMotion.standard,
      padding: padding ?? const EdgeInsets.all(AppSpacing.gutter),
      decoration: BoxDecoration(
        color: bg,
        border: border,
        borderRadius: BorderRadius.circular(AppRadius.lg),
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
