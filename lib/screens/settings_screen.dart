import 'package:flutter/material.dart';
import '../../theme/tokens.dart';
import '../../theme/theme_controller.dart';
import 'package:aliya/l10n/app_localizations.dart';
import '../components/core/aliya_card.dart';
import '../components/core/aliya_icon.dart';
import '../components/forms/aliya_segmented_control.dart';

class SettingsScreen extends StatefulWidget {
  final AliyaThemeMode themeMode;
  final ValueChanged<AliyaThemeMode> onThemeChanged;

  const SettingsScreen({
    super.key,
    required this.themeMode,
    required this.onThemeChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).aliya;

    return ListView(
      padding: const EdgeInsets.fromLTRB(24.0, 8.0, 24.0, 28.0),
      children: [
        // Header
        Text(
          AppLocalizations.of(context)!.settingsTitle,
          style: AliyaTypography.title.copyWith(color: theme.text),
        ),
        const SizedBox(height: 4.0),
        Text(
          AppLocalizations.of(context)!.settingsSubtitle,
          style: AliyaTypography.body.copyWith(color: theme.textSecondary),
        ),
        const SizedBox(height: 22.0),

        // Theme
        Padding(
          padding: const EdgeInsets.only(left: 4.0, bottom: 10.0),
          child: Text(
            AppLocalizations.of(context)!.settingsTheme,
            style: AliyaTypography.micro.copyWith(
              color: theme.textFaint,
              fontSize: 11.0,
              letterSpacing: 0.8,
            ),
          ),
        ),
        AliyaSegmentedControl<AliyaThemeMode>(
          value: widget.themeMode,
          segments: const [AliyaThemeMode.paper, AliyaThemeMode.day, AliyaThemeMode.night],
          labelBuilder: (mode) {
            switch (mode) {
              case AliyaThemeMode.paper:
                return AppLocalizations.of(context)!.themePaper;
              case AliyaThemeMode.day:
                return AppLocalizations.of(context)!.themeDay;
              case AliyaThemeMode.night:
                return AppLocalizations.of(context)!.themeNight;
            }
          },
          onChanged: widget.onThemeChanged,
        ),
        const SizedBox(height: 22.0),

        const SizedBox(height: 22.0),

        // About
        AliyaCard(
          variant: AliyaCardVariant.clay,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2.0),
                child: AliyaIcon(AliyaIconData.sunrise, size: 22.0, color: theme.accent, fill: true),
              ),
              const SizedBox(width: 14.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.aboutAliya,
                      style: AliyaTypography.body.copyWith(color: theme.text, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6.0),
                    Text(
                      AppLocalizations.of(context)!.aboutAliyaDesc,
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
