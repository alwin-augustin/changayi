import 'package:flutter/material.dart';
import '../../theme/tokens.dart';

class AliyaSegmentedControl<T> extends StatelessWidget {
  final T value;
  final List<T> segments;
  final String Function(T) labelBuilder;
  final ValueChanged<T> onChanged;

  const AliyaSegmentedControl({
    super.key,
    required this.value,
    required this.segments,
    required this.labelBuilder,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).aliya;

    return Container(
      height: 48.0,
      padding: const EdgeInsets.all(4.0),
      decoration: BoxDecoration(
        color: theme.surfaceQuiet,
        borderRadius: BorderRadius.circular(AliyaRadius.pill),
        border: Border.all(color: theme.hairline, width: 1.0),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final segmentWidth = constraints.maxWidth / segments.length;
          final selectedIndex = segments.indexOf(value);

          return Stack(
            children: [
              AnimatedPositioned(
                duration: AliyaMotion.durFast,
                curve: AliyaMotion.easeOut,
                left: selectedIndex * segmentWidth,
                top: 0,
                bottom: 0,
                width: segmentWidth,
                child: Container(
                  decoration: BoxDecoration(
                    color: theme.surface,
                    borderRadius: BorderRadius.circular(AliyaRadius.pill),
                    boxShadow: AliyaShadows.soft,
                    border: Border.all(color: theme.hairline, width: 1.0),
                  ),
                ),
              ),
              Row(
                children: segments.map((segment) {
                  final isSelected = segment == value;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => onChanged(segment),
                      behavior: HitTestBehavior.opaque,
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: AliyaMotion.durFast,
                          curve: AliyaMotion.easeOut,
                          style: AliyaTypography.label.copyWith(
                            color: isSelected ? theme.text : theme.textSecondary,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                          ),
                          child: Text(labelBuilder(segment)),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          );
        },
      ),
    );
  }
}
