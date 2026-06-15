import 'package:flutter/material.dart';
import '../../theme/tokens.dart';
import '../core/aliya_icon.dart';

class ObservationHero extends StatelessWidget {
  final String label;
  final String text;

  const ObservationHero({
    super.key,
    required this.label,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).aliya;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: AliyaTypography.label.copyWith(color: theme.textSecondary),
            ),
            const SizedBox(height: 8.0),
            Container(
              width: 24.0,
              height: 2.0,
              decoration: BoxDecoration(
                color: theme.accentSoft,
                borderRadius: BorderRadius.circular(1.0),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16.0),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              text,
              style: AliyaTypography.hero.copyWith(color: theme.text),
            ),
          ),
        ),
        const SizedBox(height: 16.0),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '— അളിയാ',
              style: AliyaTypography.body.copyWith(
                color: theme.textSecondary,
              ),
            ),
            const SizedBox(width: 8.0),
            AliyaIcon(AliyaIconData.heart, size: 16.0, color: theme.accentSoft, fill: false),
          ],
        ),
      ],
    );
  }
}
