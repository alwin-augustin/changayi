import 'package:flutter/material.dart';
import '../../theme/tokens.dart';
import '../core/aliya_hand_icon.dart';

class AliyaTabBarItem {
  final String label;
  final AliyaHandIconData icon;

  const AliyaTabBarItem({
    required this.label,
    required this.icon,
  });
}

/// HandTabBar — four crude destinations with a raised center sprout.
/// The active tab inks in clay; the center oval is the "grow" action that
/// returns to today's observation. Drawn, not engineered.
class AliyaTabBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<AliyaTabBarItem> items;

  /// The raised center action. Defaults to selecting the first (Today) tab.
  final VoidCallback? onCenter;

  const AliyaTabBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.onCenter,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).aliya;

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
  final AliyaTabBarItem item;
  final bool selected;
  final VoidCallback onTap;

  const _Tab({required this.item, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).aliya;
    final color = selected ? theme.accent : theme.textMuted;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(2.0, 9.0, 2.0, 4.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            AliyaHandIcon(
              item.icon,
              size: 24.0,
              color: color,
              strokeWidth: selected ? 1.9 : 1.5,
              seed: selected ? 5 : 30,
            ),
            const SizedBox(height: 5.0),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.visible,
              style: AliyaTypography.micro.copyWith(
                color: color,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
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
    final theme = Theme.of(context).aliya;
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
              child: AliyaHandIcon(
                AliyaHandIconData.sprout,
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
