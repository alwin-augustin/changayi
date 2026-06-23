import 'package:flutter/material.dart';
import '../../theme/tokens.dart';
import '../core/app_hand_icon.dart';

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
class AppTabBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<AppTabBarItem> items;

  /// The raised center action. Defaults to selecting the first (Today) tab.
  final VoidCallback? onCenter;

  const AppTabBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.onCenter,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;

    // Two tabs left of the center oval, the rest to the right.
    final int half = (items.length / 2).floor();
    final List<Widget> left = [
      for (int i = 0; i < half; i++)
        Expanded(child: _Tab(item: items[i], selected: currentIndex == i, onTap: () => onTap(i))),
    ];
    final List<Widget> right = [
      for (int i = half; i < items.length; i++)
        Expanded(child: _Tab(item: items[i], selected: currentIndex == i, onTap: () => onTap(i))),
    ];

    return Container(
      decoration: BoxDecoration(
        color: theme.surfaceQuiet,
        border: Border(top: BorderSide(color: theme.border, width: 1.0)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64.0,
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

  const _Tab({required this.item, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    final selectedColor = theme.accent;
    final unselectedColor = theme.textMuted;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(2.0, 9.0, 2.0, 4.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            // Ease colour and stroke between states so selection flows with the
            // screen transition instead of snapping. The wobble [seed] is held
            // constant — changing it would redraw the glyph as a different
            // hand-drawn shape, a visible pop.
            TweenAnimationBuilder<double>(
              tween: Tween(end: selected ? 1.0 : 0.0),
              duration: AppMotion.durFast,
              curve: AppMotion.easeOut,
              builder: (context, t, _) => AppHandIcon(
                item.icon,
                size: 24.0,
                color: Color.lerp(unselectedColor, selectedColor, t),
                strokeWidth: 1.5 + 0.4 * t,
                seed: 5,
              ),
            ),
            const SizedBox(height: 5.0),
            AnimatedDefaultTextStyle(
              duration: AppMotion.durFast,
              curve: AppMotion.easeOut,
              style: AppTypography.micro.copyWith(
                color: selected ? selectedColor : unselectedColor,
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
