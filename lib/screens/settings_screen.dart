import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:changayi/l10n/app_localizations.dart';
import '../../theme/tokens.dart';
import '../../theme/theme_controller.dart';
import '../components/core/changayi_logo.dart';
import '../components/forms/app_segmented_control.dart';
import '../components/motion/margin_note.dart';
import '../components/patterns/hand_underline.dart';

class SettingsScreen extends StatefulWidget {
  final AppThemeMode themeMode;
  final ValueChanged<AppThemeMode> onThemeChanged;

  const SettingsScreen({
    super.key,
    required this.themeMode,
    required this.onThemeChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _version = '1.3.0+6';

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (mounted) {
      setState(() => _version = '${info.version}+${info.buildNumber}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    final l = AppLocalizations.of(context)!;
    final isTablet = MediaQuery.sizeOf(context).width >= 600.0;

    final themeSection = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4.0, bottom: 10.0),
          child: Text(
            l.settingsThemeLabel,
            style: AppTypography.micro.copyWith(
              color: theme.textFaint,
              fontSize: 11.0,
              letterSpacing: 0.8,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        AppSegmentedControl<AppThemeMode>(
          value: widget.themeMode,
          segments: const [
            AppThemeMode.paper,
            AppThemeMode.clay,
            AppThemeMode.cotton,
            AppThemeMode.charcoal,
          ],
          labelBuilder: (mode) {
            switch (mode) {
              case AppThemeMode.paper:
                return l.themePaper;
              case AppThemeMode.clay:
                return l.themeClay;
              case AppThemeMode.cotton:
                return l.themeCotton;
              case AppThemeMode.charcoal:
                return l.themeCharcoal;
            }
          },
          onChanged: widget.onThemeChanged,
        ),
      ],
    );

    final aboutSection = Column(
      children: [
        ChangayiLogo(
          size: 40.0,
          color: ChangayiLogo.variantFor(context),
        ),
        const SizedBox(height: 16.0),
        Text(
          l.appWordmark,
          style: AppTypography.title.copyWith(
            color: theme.text,
            fontSize: isTablet ? 36.0 : 32.0,
          ),
        ),
        const SizedBox(height: 4.0),
        Text(
          '${l.aboutAppVersion} $_version',
          style: AppTypography.label.copyWith(
            color: theme.textMuted,
            fontSize: isTablet ? 16.0 : 15.0,
          ),
        ),
        const SizedBox(height: 24.0),
        Text(
          l.aboutAliyaDesc,
          textAlign: TextAlign.center,
          style: AppTypography.hand(
            fontSize: isTablet ? 19.0 : 18.0,
            height: 1.6,
          ).copyWith(color: theme.textSecondary),
        ),
        const SizedBox(height: 32.0),
        _SettingsMenuTile(
          title: l.aboutMenuAbout,
          url: 'https://changayi.vercel.app/about',
        ),
        _SettingsMenuTile(
          title: l.aboutMenuPrivacy,
          url: 'https://changayi.vercel.app/privacy',
        ),
      ],
    );

    return ListView(
      padding: EdgeInsets.fromLTRB(
        isTablet ? 48.0 : AppSpacing.gutter,
        isTablet ? 18.0 : 8.0,
        isTablet ? 48.0 : AppSpacing.gutter,
        36.0,
      ),
      children: [
        // Hand-lettered title + wobbly underline.
        Text(
          l.settingsTitle.replaceAll('.', ''),
          style: AppTypography.title.copyWith(
            color: theme.text,
            fontSize: isTablet ? 32.0 : 24.0,
          ),
        ),
        const SizedBox(height: 3.0),
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(left: 2.0),
            child: HandUnderline(
              width: isTablet ? 92.0 : 80.0,
              color: theme.text,
            ),
          ),
        ),
        const SizedBox(height: 8.0),
        Text(
          l.settingsSubtitle,
          style: AppTypography.label.copyWith(
            color: theme.textMuted,
            fontSize: isTablet ? 16.0 : 15.0,
          ),
        ),
        SizedBox(height: isTablet ? 36.0 : 28.0),

        if (!isTablet) ...[
          themeSection,
          const SizedBox(height: 48.0),
          aboutSection,
          const SizedBox(height: 64.0),
        ] else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: themeSection,
              ),
              const SizedBox(width: 48.0),
              Expanded(
                flex: 6,
                child: Container(
                  padding: const EdgeInsets.all(28.0),
                  decoration: BoxDecoration(
                    color: theme.surface,
                    border: Border.all(color: theme.border, width: 1.0),
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                  child: aboutSection,
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _SettingsMenuTile extends StatelessWidget {
  final String title;
  final String url;

  const _SettingsMenuTile({
    required this.title,
    required this.url,
  });

  Future<void> _openLink(BuildContext context) async {
    // No canLaunchUrl gate: on Android 11+ it needs a <queries> entry
    // and silently reports false for plain https otherwise.
    final opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && context.mounted) {
      showMarginNote(
        context,
        text: AppLocalizations.of(context)!.linkOpenFailedNote,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    return InkWell(
      onTap: () => _openLink(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: AppTypography.body.copyWith(
                color: theme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: theme.textMuted,
              size: 20.0,
            ),
          ],
        ),
      ),
    );
  }
}
