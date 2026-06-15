import 'package:flutter/material.dart';
import '../../theme/tokens.dart';

class AliyaSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const AliyaSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).aliya;

    final Color bgColor = value ? theme.surfaceClay : theme.surfaceQuiet;
    final Color thumbColor = value ? theme.accent : theme.textFaint;
    final Alignment thumbAlignment = value ? Alignment.centerRight : Alignment.centerLeft;

    return GestureDetector(
      onTap: () => onChanged(!value),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: AliyaMotion.durFast,
        curve: AliyaMotion.easeOut,
        width: 50.0,
        height: 30.0,
        padding: const EdgeInsets.all(4.0),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(AliyaRadius.pill),
          border: Border.all(
            color: value ? theme.accentWash : theme.hairline,
            width: 1.0,
          ),
        ),
        child: AnimatedAlign(
          duration: AliyaMotion.durFast,
          curve: AliyaMotion.easeOut,
          alignment: thumbAlignment,
          child: Container(
            width: 22.0,
            height: 22.0,
            decoration: BoxDecoration(
              color: thumbColor,
              shape: BoxShape.circle,
              boxShadow: AliyaShadows.soft,
            ),
          ),
        ),
      ),
    );
  }
}
