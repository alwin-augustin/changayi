import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../theme/tokens.dart';
import '../core/app_hand_icon.dart';
import '../motion/motion_scope.dart';

class AppTabBarItem {
  final String label;
  final AppHandIconData icon;

  const AppTabBarItem({
    required this.label,
    required this.icon,
  });
}

/// HandTabBar — four crude destinations with a raised center sprout.
/// The active tab inks in clay; the center oval is the "grow" action that
/// returns to today's observation. Drawn, not engineered.
///
/// Motion: icons never animate individually — they switch instantly. Only
/// the label eases: ink darkens on the selected tab, the others rest muted.
class AppTabBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<AppTabBarItem> items;

  /// The raised center action. Defaults to selecting the first (Today) tab.
  final VoidCallback? onCenter;

  /// The tab whose icon can be pulsed and targeted by the save-a-stone
  /// drift. [pulseItemKey] is attached to that tab's icon so overlays can
  /// find its position; when [pulse] fires true the icon inks to accent
  /// ([AppMotion.quick]) and releases ([AppMotion.normal]).
  final int? pulseIndex;
  final GlobalKey? pulseItemKey;
  final ValueListenable<bool>? pulse;

  const AppTabBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.onCenter,
    this.pulseIndex,
    this.pulseItemKey,
    this.pulse,
  });

  Widget _tab(int i) {
    final pulsed = i == pulseIndex;
    return Expanded(
      child: _Tab(
        item: items[i],
        selected: currentIndex == i,
        onTap: () => onTap(i),
        iconKey: pulsed ? pulseItemKey : null,
        pulse: pulsed ? pulse : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;

    // Two tabs left of the center oval, the rest to the right.
    final int half = (items.length / 2).floor();
    final List<Widget> left = [for (int i = 0; i < half; i++) _tab(i)];
    final List<Widget> right = [
      for (int i = half; i < items.length; i++) _tab(i),
    ];

    return Container(
      decoration: BoxDecoration(
        // Same material as the page body — the bar is part of the sheet,
        // separated only by a hairline crease, never a colour change.
        color: theme.bg,
        border: Border(top: BorderSide(color: theme.border, width: 1.0)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: AppSpacing.tabBarHeight,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              ...left,
              SizedBox(
                width: 64.0,
                child: Center(
                  child: _CenterGrow(
                    onTap: onCenter ?? () => onTap(0),
                  ),
                ),
              ),
              ...right,
            ],
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final AppTabBarItem item;
  final bool selected;
  final VoidCallback onTap;
  final GlobalKey? iconKey;
  final ValueListenable<bool>? pulse;

  const _Tab({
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
      size: 24.0,
      color: Color.lerp(restColor, theme.accent, accentBlend),
      strokeWidth: selected ? 1.9 : 1.5,
      // The wobble seed is held constant — changing it would redraw the
      // glyph as a different hand-drawn shape, a visible pop.
      seed: 5,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;

    // Icons switch instantly with selection; only the pulse (a stone
    // landing in the cairn) briefly inks the glyph and lets it rest back.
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

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(2.0, 9.0, 2.0, 4.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            icon,
            const SizedBox(height: 5.0),
            // Only the label animates: ink darkens into the page's text
            // colour on the selected tab.
            AnimatedDefaultTextStyle(
              duration: context.motion(AppMotion.normal),
              curve: AppMotion.standard,
              style: AppTypography.micro.copyWith(
                color: selected ? theme.text : theme.textMuted,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
              ),
              child: Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.visible,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Raised wobbly oval with a clay sprout — the "grow" / return-to-today action.
class _CenterGrow extends StatelessWidget {
  final VoidCallback onTap;
  const _CenterGrow({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Transform.translate(
        offset: const Offset(0, -12.0),
        child: SizedBox(
          width: 52.0,
          height: 64.0,
          child: CustomPaint(
            painter: _OvalPainter(
              fill: theme.bg,
              stroke: theme.textSecondary,
            ),
            child: Center(
              child: AppHandIcon(
                AppHandIconData.sprout,
                size: 26.0,
                color: theme.accent,
                seed: 3,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OvalPainter extends CustomPainter {
  final Color fill;
  final Color stroke;

  _OvalPainter({required this.fill, required this.stroke});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: 42.0,
      height: 58.0,
    );
    canvas.drawOval(rect, Paint()..color = fill);
    canvas.drawOval(
      rect,
      Paint()
        ..color = stroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
  }

  @override
  bool shouldRepaint(covariant _OvalPainter old) =>
      old.fill != fill || old.stroke != stroke;
}
