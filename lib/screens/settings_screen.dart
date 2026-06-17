import 'package:flutter/material.dart';
import 'package:aliya/l10n/app_localizations.dart';
import '../../theme/tokens.dart';
import '../../theme/theme_controller.dart';
import '../components/core/aliya_card.dart';
import '../components/core/aliya_hand_icon.dart';
import '../components/forms/aliya_segmented_control.dart';
import '../components/patterns/handwritten_text.dart';
import '../components/patterns/hand_underline.dart';

class SettingsScreen extends StatelessWidget {
  final AliyaThemeMode themeMode;
  final ValueChanged<AliyaThemeMode> onThemeChanged;

  const SettingsScreen({
    super.key,
    required this.themeMode,
    required this.onThemeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).aliya;
    final l = AppLocalizations.of(context)!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AliyaSpacing.gutter,
        8.0,
        AliyaSpacing.gutter,
        28.0,
      ),
      children: [
        // Hand-lettered title + wobbly underline.
        Text(
          l.settingsTitle.replaceAll('.', ''),
          style: AliyaTypography.title.copyWith(color: theme.text),
        ),
        const SizedBox(height: 3.0),
        Padding(
          padding: const EdgeInsets.only(left: 2.0),
          child: HandUnderline(width: 92.0, color: theme.text),
        ),
        const SizedBox(height: 8.0),
        Text(
          l.settingsSubtitle,
          style: AliyaTypography.label.copyWith(color: theme.textMuted),
        ),
        const SizedBox(height: 28.0),

        // Theme section — uppercase letter-spaced 11px micro label, then segments.
        Padding(
          padding: const EdgeInsets.only(left: 4.0, bottom: 10.0),
          child: Text(
            l.settingsThemeLabel,
            style: AliyaTypography.micro.copyWith(
              color: theme.textFaint,
              fontSize: 11.0,
              letterSpacing: 0.8,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        AliyaSegmentedControl<AliyaThemeMode>(
          value: themeMode,
          segments: const [
            AliyaThemeMode.paper,
            AliyaThemeMode.day,
            AliyaThemeMode.night,
          ],
          labelBuilder: (mode) {
            switch (mode) {
              case AliyaThemeMode.paper:
                return l.themePaper;
              case AliyaThemeMode.day:
                return l.themeDay;
              case AliyaThemeMode.night:
                return l.themeNight;
            }
          },
          onChanged: onThemeChanged,
        ),
        const SizedBox(height: 28.0),

        // About — clay-washed card. The hand-written line lives here.
        AliyaCard(
          variant: AliyaCardVariant.clay,
          padding: const EdgeInsets.all(20.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2.0),
                child: AliyaHandIcon(
                  AliyaHandIconData.sprout,
                  size: 24.0,
                  color: theme.accent,
                  seed: 3,
                ),
              ),
              const SizedBox(width: 14.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.aboutAliya,
                      style: AliyaTypography.body.copyWith(
                        color: theme.text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6.0),
                    HandwrittenText(
                      text: l.aboutAliyaDesc,
                      seed: 'about',
                      style: AliyaTypography.handBody.copyWith(
                        color: theme.textSecondary,
                        fontSize: 20.0,
                        height: 1.52,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
