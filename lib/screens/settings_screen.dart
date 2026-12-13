import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:changayi/l10n/app_localizations.dart';
import '../../theme/layout_tokens.dart';
import '../../theme/tokens.dart';
import '../../theme/theme_controller.dart';
import '../components/core/app_card.dart';
import '../components/core/app_hand_icon.dart';
import '../components/core/changayi_logo.dart';
import '../components/forms/app_segmented_control.dart';
import '../components/motion/margin_note.dart';
import '../components/patterns/hand_underline.dart';
import '../state/reading_prefs.dart';

class SettingsScreen extends StatefulWidget {
  final AppThemeMode themeMode;
  final ValueChanged<AppThemeMode> onThemeChanged;
  final ReadingPrefsController? readingPrefs;
  final Future<void> Function(int?)? onReminderHourChanged;

  const SettingsScreen({
    super.key,
    required this.themeMode,
    required this.onThemeChanged,
    this.readingPrefs,
    this.onReminderHourChanged,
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
    final bottomChrome = AppLayout.bottomChromePadding(context);

    final themeSection = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4.0, bottom: 10.0),
          child: Semantics(
            header: true,
            child: Text(
              l.settingsThemeLabel,
              style: AppTypography.caption.copyWith(color: theme.textSecondary),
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

    final prefs = widget.readingPrefs;
    Widget? buildPrefsSection({required bool compactHeight}) {
      if (prefs == null) return null;
      return AnimatedBuilder(
        animation: prefs,
        builder: (context, _) {
          final int? activeHour =
              prefs.reminderEnabled ? prefs.reminderHour : null;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 4.0, bottom: 10.0),
                child: Semantics(
                  header: true,
                  child: Text(
                    l.settingsTextSizeLabel,
                    style: AppTypography.caption.copyWith(
                      color: theme.textSecondary,
                    ),
                  ),
                ),
              ),
              AppSegmentedControl<bool>(
                value: prefs.largeText,
                segments: const [false, true],
                labelBuilder: (large) =>
                    large ? l.textSizeLarge : l.textSizeNormal,
                onChanged: prefs.setLargeText,
              ),
              SizedBox(height: compactHeight ? 10.0 : 16.0),
              Semantics(
                toggled: prefs.typewriterEnabled,
                label: l.settingsTypewriterLabel,
                onTap: () => prefs.setTypewriterEnabled(!prefs.typewriterEnabled),
                child: InkWell(
                  excludeFromSemantics: true,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  onTap: () =>
                      prefs.setTypewriterEnabled(!prefs.typewriterEnabled),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4.0,
                      vertical: 8.0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: ExcludeSemantics(
                            child: Text(
                              l.settingsTypewriterLabel,
                              style: AppTypography.body.copyWith(
                                color: theme.textSecondary,
                                fontSize: 15.0,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12.0),
                        ExcludeSemantics(
                          child: ExcludeFocus(
                            child: Switch(
                              value: prefs.typewriterEnabled,
                              onChanged: prefs.setTypewriterEnabled,
                              activeThumbColor: theme.accentInk,
                              activeTrackColor: theme.accentWash,
                              inactiveThumbColor: theme.textMuted,
                              inactiveTrackColor: theme.surfaceQuiet,
                              trackOutlineColor: WidgetStatePropertyAll(
                                theme.hairline,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: compactHeight ? 12.0 : 22.0),
              Padding(
                padding: const EdgeInsets.only(left: 4.0, bottom: 10.0),
                child: Semantics(
                  header: true,
                  child: Text(
                    l.settingsReminderLabel,
                    style: AppTypography.caption.copyWith(
                      color: theme.textSecondary,
                    ),
                  ),
                ),
              ),
              AppSegmentedControl<int?>(
                value: activeHour,
                segments: const [null, 7, 8, 9],
                labelBuilder: (hour) {
                  switch (hour) {
                    case 7:
                      return l.reminderTime7;
                    case 8:
                      return l.reminderTime8;
                    case 9:
                      return l.reminderTime9;
                    default:
                      return l.reminderOff;
                  }
                },
                onChanged: (hour) {
                  final handler = widget.onReminderHourChanged;
                  if (handler != null) {
                    handler(hour);
                  } else {
                    prefs.setReminder(enabled: hour != null, hour: hour);
                  }
                },
              ),
            ],
          );
        },
      );
    }

    Widget buildAboutSection({required bool wideStyle}) {
      return Column(
        children: [
          Semantics(
            container: true,
            child: Column(
              children: [
                ExcludeSemantics(
                  child: ChangayiLogo(
                    size: 40.0,
                    color: ChangayiLogo.variantFor(context),
                  ),
                ),
                const SizedBox(height: 16.0),
                Semantics(
                  header: true,
                  child: Text(
                    l.appWordmark,
                    style: AppTypography.title.copyWith(
                      color: theme.text,
                      fontSize: wideStyle ? 36.0 : 32.0,
                    ),
                  ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  '${l.aboutAppVersion} $_version',
                  style: AppTypography.label.copyWith(
                    color: theme.textMuted,
                    fontSize: wideStyle ? 16.0 : 15.0,
                  ),
                ),
                const SizedBox(height: 24.0),
                Text(
                  l.aboutAliyaDesc,
                  textAlign: TextAlign.center,
                  style: AppTypography.hand(
                    fontSize: wideStyle ? 19.0 : 18.0,
                    height: 1.6,
                  ).copyWith(color: theme.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32.0),
          _SettingsMenuTile(
            title: l.aboutMenuAbout,
            url: 'https://changayi.vercel.app/about',
          ),
          Container(height: 1.0, color: theme.hairline),
          _SettingsMenuTile(
            title: l.aboutMenuPrivacy,
            url: 'https://changayi.vercel.app/privacy',
          ),
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final paneWidth = constraints.maxWidth;
        final textScale = MediaQuery.textScalerOf(context).scale(1.0);
        final wideStyle = paneWidth >= 500.0;
        final compactHeight =
            AppLayout.isCompactHeight(constraints.maxHeight, textScale: textScale);
        final twoColumn = AppLayout.useTwoColumnSettings(context, paneWidth);
        final hPad = AppLayout.horizontalGutter(paneWidth);
        final maxWidth = twoColumn
            ? AppLayout.spreadMaxWidth
            : AppLayout.centeredPageMaxWidth;
        final prefsSection = buildPrefsSection(compactHeight: compactHeight);

        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                hPad,
                compactHeight ? (wideStyle ? 10.0 : 6.0) : (wideStyle ? 18.0 : 8.0),
                hPad,
                36.0 + bottomChrome,
              ),
              children: [
                // Hand-lettered title + wobbly underline.
                Semantics(
                  container: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          l.settingsTitle.replaceAll('.', ''),
                          style: AppTypography.title.copyWith(
                            color: theme.text,
                            fontSize: wideStyle ? 30.0 : 24.0,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5.0),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 2.0),
                          child: HandUnderline(
                            width: wideStyle ? 92.0 : 80.0,
                            strokeWidth: 1.8,
                            color: theme.accentInk.withValues(alpha: 0.72),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10.0),
                      Text(
                        l.settingsSubtitle,
                        style: AppTypography.label.copyWith(
                          color: theme.textMuted,
                          fontSize: wideStyle ? 16.0 : 15.0,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: compactHeight ? 18.0 : (wideStyle ? 32.0 : 28.0),
                ),
                if (!twoColumn) ...[
                  themeSection,
                  if (prefsSection != null) ...[
                    SizedBox(height: compactHeight ? 18.0 : 28.0),
                    prefsSection,
                  ],
                  const SizedBox(height: 40.0),
                  Container(height: 1.0, color: theme.hairline),
                  const SizedBox(height: 32.0),
                  buildAboutSection(wideStyle: wideStyle),
                  const SizedBox(height: 64.0),
                ] else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            themeSection,
                            if (prefsSection != null) ...[
                              const SizedBox(height: 28.0),
                              prefsSection,
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 48.0),
                      Expanded(
                        flex: 5,
                        child: AppCard(
                          variant: AppCardVariant.raised,
                          padding: const EdgeInsets.all(28.0),
                          child: buildAboutSection(wideStyle: true),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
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
    return Semantics(
      link: true,
      label: title,
      onTap: () => _openLink(context),
      child: InkWell(
        excludeFromSemantics: true,
        onTap: () => _openLink(context),
        child: ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 18.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: AppTypography.body.copyWith(
                      color: theme.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 12.0),
                AppHandIcon(
                  AppHandIconData.chevronRight,
                  size: 18.0,
                  color: theme.textSecondary,
                  rough: 1.0,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
