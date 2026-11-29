import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../theme/tokens.dart';
import '../core/app_hand_icon.dart';
import '../motion/motion_scope.dart';
import '../patterns/hand_underline.dart';
import 'app_tab_bar.dart';

/// AppNavigationRail — handcrafted vertical navigation rail for tablets and
/// large screens. Drawn in the same paper-and-ink voice as the rest of the app.
class AppNavigationRail extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<AppTabBarItem> items;

  /// The tab whose icon can be pulsed and targeted by the save-a-stone drift.
  final int? pulseIndex;
  final GlobalKey? pulseItemKey;
  final ValueListenable<bool>? pulse;

  const AppNavigationRail({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.pulseIndex,
    this.pulseItemKey,
    this.pulse,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;

    return Container(
      width: 104.0,
      decoration: BoxDecoration(
        color: theme.bg,
        border: Border(
          right: BorderSide(color: theme.border, width: 1.0),
        ),
      ),
      child: SafeArea(
        right: false,
        child: Column(
          children: [
            const SizedBox(height: 20.0),
            // Hand-lettered brand head 'ച' at top of the rail
            ExcludeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'ച',
                    style: AppTypography.wordmark.copyWith(
                      color: theme.text,
                      fontSize: 26.0,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  HandUnderline(
                    width: 38.0,
                    color: theme.accent.withValues(alpha: 0.72),
                    strokeWidth: 1.8,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32.0),

            // Navigation Destinations
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    for (int i = 0; i < items.length; i++) ...[
                      _RailTab(
                        item: items[i],
                        selected: currentIndex == i,
                        onTap: () => onTap(i),
                        iconKey: i == pulseIndex ? pulseItemKey : null,
                        pulse: i == pulseIndex ? pulse : null,
                      ),
                      const SizedBox(height: 16.0),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RailTab extends StatelessWidget {
  final AppTabBarItem item;
  final bool selected;
  final VoidCallback onTap;
  final GlobalKey? iconKey;
  final ValueListenable<bool>? pulse;

  const _RailTab({
    required this.item,
    required this.selected,
    required this.onTap,
    this.iconKey,
    this.pulse,
  });

  Widget _icon(BuildContext context, {required double accentBlend}) {
    final theme = Theme.of(context).app;
    final restColor = selected ? theme.accent : theme.textMuted;
    return AppHandIcon(
      item.icon,
      size: 26.0,
      color: Color.lerp(restColor, theme.accent, accentBlend),
      strokeWidth: selected ? 1.9 : 1.5,
      seed: 5,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;

    Widget icon = pulse == null
        ? _icon(context, accentBlend: 0)
        : ValueListenableBuilder<bool>(
            valueListenable: pulse!,
            builder: (context, pulsing, _) => TweenAnimationBuilder<double>(
              tween: Tween(end: pulsing ? 1.0 : 0.0),
              duration: context
                  .motion(pulsing ? AppMotion.quick : AppMotion.normal),
              curve: AppMotion.standard,
              builder: (context, t, _) => _icon(context, accentBlend: t),
            ),
          );

    if (iconKey != null) {
      icon = KeyedSubtree(key: iconKey, child: icon);
    }

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: ExcludeSemantics(
          child: AnimatedContainer(
            duration: context.motion(AppMotion.normal),
            curve: AppMotion.standard,
            width: 84.0,
            padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 6.0),
            decoration: BoxDecoration(
              color: selected ? theme.accentWash : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                icon,
                const SizedBox(height: 6.0),
                AnimatedDefaultTextStyle(
                  duration: context.motion(AppMotion.normal),
                  curve: AppMotion.standard,
                  style: AppTypography.micro.copyWith(
                    color: selected ? theme.text : theme.textMuted,
                    fontSize: 13.0,
                  ),
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.visible,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
