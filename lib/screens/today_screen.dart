import 'package:flutter/material.dart';
import '../../theme/tokens.dart';
import 'package:aliya/l10n/app_localizations.dart';
import '../components/core/aliya_icon_button.dart';
import '../components/core/aliya_icon.dart';
import '../components/patterns/observation_hero.dart';
import '../components/patterns/action_bar.dart';
import '../components/patterns/next_card.dart';
import '../state/app_state.dart';
import '../utils/share_utils.dart';

class TodayScreen extends StatefulWidget {
  final VoidCallback onSettings;

  const TodayScreen({
    super.key,
    required this.onSettings,
  });

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  final GlobalKey _shareKey = GlobalKey();


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).aliya;
    final appState = AppStateProvider.of(context);

    if (appState.errorMessage != null) {
      return Center(
        child: Text(
          appState.errorMessage!,
          style: TextStyle(color: theme.text, fontFamily: 'Manjari', fontSize: 16),
        ),
      );
    }

    if (appState.isLoading) {
      return Center(child: CircularProgressIndicator(color: theme.accent));
    }

    final observation = appState.currentObservation;
    if (observation == null) return const SizedBox();

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AliyaSpacing.gutter,
        8.0,
        AliyaSpacing.gutter,
        AliyaSpacing.gutter,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    RichText(
                      text: TextSpan(
                        style: AliyaTypography.wordmark.copyWith(color: theme.text),
                        children: [
                          TextSpan(text: AppLocalizations.of(context)!.appWordmark),
                          TextSpan(
                            text: '.',
                            style: TextStyle(color: theme.accent),
                          ),
                        ],
                      ),
                    ),
                    AliyaIconButton(
                      icon: AliyaIconData.settings,
                      size: AliyaIconButtonSize.md,
                      onPressed: widget.onSettings,
                    ),
                  ],
                ),
                
                const Spacer(flex: 1),

                // Hero
                Expanded(
                  flex: 8,
                  child: RepaintBoundary(
                    key: _shareKey,
                    child: Container(
                      color: theme.bg,
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: ObservationHero(
                          label: AppLocalizations.of(context)!.todaySays,
                          text: observation.content,
                        ),
                      ),
                    ),
                  ),
                ),

                const Spacer(flex: 2),

                // Actions
                ActionBar(
                  onShare: () => ShareUtils.shareWidgetAsImage(_shareKey),
                  onBookmark: appState.toggleSave,
                  onHeart: appState.toggleLike,
                  isBookmarked: appState.isCurrentSaved,
                  isHearted: appState.isCurrentLiked,
                ),

                const SizedBox(height: 16.0),

                // Next
                const NextCard(),
        ],
      ),
    );
  }
}
