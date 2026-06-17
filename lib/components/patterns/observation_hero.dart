import 'package:flutter/material.dart';
import '../../theme/tokens.dart';
import '../core/aliya_icon.dart';
import 'handwritten_text.dart';

/// The heart of Aliya — today's observation. A quiet overline, the clay
/// daily-dash, the handwritten observation (Chilanka, large, unhurried),
/// and Aliya's signature.
class ObservationHero extends StatelessWidget {
  final String label;
  final String text;
  final Object seed;
  final double fontSize;

  const ObservationHero({
    super.key,
    required this.label,
    required this.text,
    required this.seed,
    this.fontSize = 34.0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).aliya;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AliyaTypography.label.copyWith(color: theme.textSecondary),
        ),
        const SizedBox(height: 10.0),
        // Clay daily-dash, the small underline mark.
        Container(
          width: 24.0,
          height: 2.0,
          decoration: BoxDecoration(
            color: theme.accentSoft,
            borderRadius: BorderRadius.circular(1.0),
          ),
        ),
        const SizedBox(height: 20.0),
        // The observation, handwritten and generous.
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: AliyaSpacing.readable),
              child: HandwrittenText(
                text: text,
                seed: seed,
                style: AliyaTypography.hero.copyWith(
                  color: theme.text,
                  fontSize: fontSize,
                  height: 1.52,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20.0),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '— അളിയാ',
              style: AliyaTypography.body.copyWith(color: theme.textSecondary),
            ),
            const SizedBox(width: 8.0),
            AliyaIcon(
              AliyaIconData.heart,
              size: 16.0,
              color: theme.accentSoft,
              fill: false,
            ),
          ],
        ),
      ],
    );
  }
}
