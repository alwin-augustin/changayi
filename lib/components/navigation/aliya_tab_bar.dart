import 'package:flutter/material.dart';
import '../../theme/tokens.dart';
import '../core/aliya_icon.dart';

class AliyaTabBarItem {
  final String label;
  final AliyaIconData icon;
  final AliyaIconData? activeIcon;

  const AliyaTabBarItem({
    required this.label,
    required this.icon,
    this.activeIcon,
  });
}

class AliyaTabBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<AliyaTabBarItem> items;

  const AliyaTabBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).aliya;

    return Container(
      decoration: BoxDecoration(
        color: theme.bgElevated,
        border: Border(
          top: BorderSide(color: theme.hairline, width: 1.0),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60.0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (index) {
              final isSelected = currentIndex == index;
              final item = items[index];
              
              // Only fill home and stones when active, as requested.
              // Actually pencil and smile can't easily be "filled" the same way, but AliyaIcon supports fill:true
              final bool shouldFill = isSelected && 
                  (item.icon == AliyaIconData.home || item.icon == AliyaIconData.stones || item.icon == AliyaIconData.smile);

              return Expanded(
                child: GestureDetector(
                  onTap: () => onTap(index),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AliyaIcon(
                        isSelected && item.activeIcon != null ? item.activeIcon! : item.icon,
                        size: 24.0,
                        color: isSelected ? theme.text : theme.textMuted,
                        fill: shouldFill,
                      ),
                      const SizedBox(height: 4.0),
                      AnimatedDefaultTextStyle(
                        duration: AliyaMotion.durFast,
                        curve: AliyaMotion.easeOut,
                        style: AliyaTypography.micro.copyWith(
                          color: isSelected ? theme.text : theme.textMuted,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                        ),
                        child: Text(item.label),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
