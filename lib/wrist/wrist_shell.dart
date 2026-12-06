import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:changayi/l10n/app_localizations.dart';

import '../components/core/app_hand_icon.dart';
import '../components/core/app_icon.dart';
import '../components/motion/motion_scope.dart';
import '../models/observation.dart';
import '../state/app_state.dart';
import '../state/reading_prefs.dart';
import '../theme/theme_controller.dart';
import '../theme/tokens.dart';
import '../utils/analytics_service.dart';
import '../utils/ml_date.dart';

const MethodChannel _kDeviceChannel =
    MethodChannel('com.alchamentry.changayi/device');

String _formatWristClock(DateTime now) {
  final hh = now.hour.toString().padLeft(2, '0');
  final mm = now.minute.toString().padLeft(2, '0');
  return '$hh:$mm';
}

/// Splits an observation body into stanza pages for circular wrist screens,
/// stripping a leading greeting line (`ചങ്ങായി,`) to match notification and
/// wearable strategy rules.
List<String> splitWristStanzas(String content) {
  final rawLines = content.split('\n');
  final String body = (rawLines.isNotEmpty && rawLines.first.trim() == 'ചങ്ങായി,')
      ? rawLines.skip(1).join('\n').trim()
      : content.trim();
  final stanzas = body
      .split(RegExp(r'\n\s*\n'))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList(growable: false);
  return stanzas.isEmpty && body.isNotEmpty ? [body] : stanzas;
}

enum _WristView { today, menu, stones, stoneDetail, settings }

/// Purpose-built round smartwatch surface matching Changayi's Charcoal voice
/// (`#2B2723`) and Equatorial Stanza Paging ergonomics (`192dp`–`227dp+`).
/// Tapping today's quote opens a quiet destination hub for Stones & Settings.
class WristShell extends StatefulWidget {
  final AnalyticsService analytics;
  final AppThemeMode? themeMode;
  final Future<void> Function(AppThemeMode mode)? onThemeChanged;
  final ReadingPrefsController? readingPrefs;
  final Future<void> Function(int? hour)? onReminderHourChanged;

  const WristShell({
    super.key,
    this.analytics = const NoOpAnalyticsService(),
    this.themeMode,
    this.onThemeChanged,
    this.readingPrefs,
    this.onReminderHourChanged,
  });

  @override
  State<WristShell> createState() => _WristShellState();
}

class _WristShellState extends State<WristShell> {
  final PageController _todayPageController = PageController();
  final ScrollController _menuScrollController = ScrollController();
  final ScrollController _stonesScrollController = ScrollController();
  final ScrollController _settingsScrollController = ScrollController();
  final GlobalKey<_WristObservationReaderState> _todayReaderKey = GlobalKey();
  final GlobalKey<_WristObservationReaderState> _detailReaderKey = GlobalKey();
  int _todayPageIndex = 0;
  String? _lastObservationId;
  bool _showKeptConfirmation = false;
  Timer? _keptTimer;
  Timer? _clockTimer;
  late String _clockText = _formatWristClock(DateTime.now());
  String? _loggedReadId;

  _WristView _view = _WristView.today;
  Observation? _selectedStone;
  AppThemeMode? _watchThemeOverride;

  @override
  void initState() {
    super.initState();
    widget.readingPrefs?.addListener(_onPrefsChanged);
    _kDeviceChannel.setMethodCallHandler(_handleDeviceCall);
    _clockTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      final next = _formatWristClock(DateTime.now());
      if (next != _clockText && mounted) {
        setState(() => _clockText = next);
      }
    });
  }

  @override
  void didUpdateWidget(covariant WristShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.readingPrefs, widget.readingPrefs)) {
      oldWidget.readingPrefs?.removeListener(_onPrefsChanged);
      widget.readingPrefs?.addListener(_onPrefsChanged);
    }
  }

  void _onPrefsChanged() {
    if (mounted) setState(() {});
  }

  Future<dynamic> _handleDeviceCall(MethodCall call) async {
    if (call.method != 'rotaryScroll' || !mounted) return null;
    final delta = (call.arguments as num?)?.toDouble();
    if (delta == null || delta == 0.0) return null;

    switch (_view) {
      case _WristView.today:
        _todayReaderKey.currentState?.handleRotaryScroll(delta);
      case _WristView.stoneDetail:
        _detailReaderKey.currentState?.handleRotaryScroll(delta);
      case _WristView.menu:
        _scrollByDelta(_menuScrollController, delta);
      case _WristView.stones:
        _scrollByDelta(_stonesScrollController, delta);
      case _WristView.settings:
        _scrollByDelta(_settingsScrollController, delta);
    }
    return null;
  }

  void _scrollByDelta(ScrollController controller, double delta) {
    if (!controller.hasClients) return;
    final max = controller.position.maxScrollExtent;
    if (max <= 0) return;
    controller.jumpTo((controller.offset + delta).clamp(0.0, max));
  }

  @override
  void dispose() {
    widget.readingPrefs?.removeListener(_onPrefsChanged);
    _kDeviceChannel.setMethodCallHandler(null);
    _clockTimer?.cancel();
    _keptTimer?.cancel();
    _todayPageController.dispose();
    _menuScrollController.dispose();
    _stonesScrollController.dispose();
    _settingsScrollController.dispose();
    super.dispose();
  }

  AppThemeMode get _effectiveThemeMode {
    if (widget.readingPrefs?.watchThemeChosen == true) {
      return widget.themeMode ?? _watchThemeOverride ?? AppThemeMode.charcoal;
    }
    return _watchThemeOverride ?? AppThemeMode.charcoal;
  }

  AppThemeExtension _themeExtensionFor(AppThemeMode mode) {
    return switch (mode) {
      AppThemeMode.paper => AppThemeExtension.paper,
      AppThemeMode.clay => AppThemeExtension.clay,
      AppThemeMode.cotton => AppThemeExtension.cotton,
      AppThemeMode.charcoal => AppThemeExtension.charcoal,
    };
  }

  void _syncObservationChange(Observation? obs) {
    if (obs == null || obs.id == _lastObservationId) return;
    _lastObservationId = obs.id;
    _todayPageIndex = 0;
    _showKeptConfirmation = false;
    if (_todayPageController.hasClients) {
      _todayPageController.jumpToPage(0);
    }
    if (_loggedReadId != obs.id) {
      _loggedReadId = obs.id;
      widget.analytics.observationRead(
        date: obs.publishDate,
        category: obs.category,
      );
    }
  }

  Future<void> _handleKeep(AppStateController controller, bool wasSaved) async {
    unawaited(HapticFeedback.lightImpact());
    if (!wasSaved) {
      setState(() => _showKeptConfirmation = true);
      _keptTimer?.cancel();
      _keptTimer = Timer(const Duration(milliseconds: 1500), () {
        if (mounted) {
          setState(() => _showKeptConfirmation = false);
        }
      });
    } else {
      setState(() => _showKeptConfirmation = false);
    }
    await controller.toggleSave();
  }

  void _handleBack() {
    setState(() {
      switch (_view) {
        case _WristView.today:
          break;
        case _WristView.menu:
          _view = _WristView.today;
          break;
        case _WristView.stones:
        case _WristView.settings:
          _view = _WristView.menu;
          break;
        case _WristView.stoneDetail:
          _selectedStone = null;
          _view = _WristView.stones;
          break;
      }
    });
  }

  DateTime _observationDate(Observation? obs) {
    if (obs != null) {
      final parsed = DateTime.tryParse(obs.publishDate);
      if (parsed != null) return parsed;
    }
    return DateTime.now();
  }

  String _formatWristDate(
    DateTime date,
    double diameter, {
    bool includeYear = true,
  }) {
    if (!includeYear || diameter < 205.0) {
      return '${date.day} ${mlMonthFull(date.month)}';
    }
    return formatMlDate(date);
  }

  String _firstLinePreview(String content) {
    for (final raw in content.split('\n')) {
      final line = raw.trim();
      if (line.isEmpty || line == 'ചങ്ങായി,') continue;
      return line;
    }
    return content.trim();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final l = AppLocalizations.of(context)!;
    final palette = _themeExtensionFor(_effectiveThemeMode);
    final prefs = widget.readingPrefs;
    final textScale = prefs?.fontScaleMultiplier ?? 1.0;

    if (state.isLoading) {
      return ColoredBox(color: palette.bg);
    }

    final obs = state.currentObservation;
    _syncObservationChange(obs);

    return Theme(
      data: Theme.of(context).copyWith(
        extensions: <ThemeExtension<dynamic>>[palette],
      ),
      child: PopScope(
        canPop: _view == _WristView.today,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _handleBack();
        },
        child: Scaffold(
          backgroundColor: palette.bg,
          body: LayoutBuilder(
            builder: (context, constraints) {
              final diameter = constraints.biggest.shortestSide;
              return Center(
                child: SizedBox(
                  width: diameter,
                  height: diameter,
                  child: switch (_view) {
                    _WristView.today => _buildToday(
                        context,
                        state: state,
                        l: l,
                        palette: palette,
                        obs: obs,
                        diameter: diameter,
                        textScale: textScale,
                      ),
                    _WristView.menu => _buildMenu(
                        context,
                        l: l,
                        palette: palette,
                        diameter: diameter,
                        stonesCount: state.savedStones.length,
                      ),
                    _WristView.stones => _buildStones(
                        context,
                        state: state,
                        l: l,
                        palette: palette,
                        diameter: diameter,
                      ),
                    _WristView.stoneDetail => _buildStoneDetail(
                        context,
                        l: l,
                        palette: palette,
                        diameter: diameter,
                        textScale: textScale,
                      ),
                    _WristView.settings => _buildSettings(
                        context,
                        l: l,
                        palette: palette,
                        diameter: diameter,
                        prefs: prefs,
                      ),
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildToday(
    BuildContext context, {
    required AppStateController state,
    required AppLocalizations l,
    required AppThemeExtension palette,
    required Observation? obs,
    required double diameter,
    required double textScale,
  }) {
    final stanzas = obs == null
        ? <String>[l.notificationBody]
        : splitWristStanzas(obs.content);
    final pageCount = stanzas.length;
    final safePage = _todayPageIndex.clamp(0, pageCount - 1);
    final isLastPage = safePage >= pageCount - 1;
    final isSaved = state.isCurrentSaved;
    final actionMaxWidth = diameter < 205.0
        ? (diameter * 0.53).clamp(96.0, 108.0)
        : (diameter * 0.54).clamp(96.0, 124.0);
    final bottomPad = diameter < 205.0 ? 12.0 : 16.0;

    return _WristObservationReader(
      key: _todayReaderKey,
      diameter: diameter,
      palette: palette,
      clockLabel: _clockText,
      dateLabel: _formatWristDate(_observationDate(obs), diameter),
      stanzas: stanzas,
      pageController: _todayPageController,
      currentPage: safePage,
      textScale: textScale,
      onPageChanged: (index) => setState(() => _todayPageIndex = index),
      onTapQuote: () => setState(() => _view = _WristView.menu),
      quoteHint: '${l.tabStones}, ${l.tabSettings}',
      bottomSlot: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 48.0,
            child: Center(
              child: isLastPage
                  ? (_showKeptConfirmation
                        ? Semantics(
                            liveRegion: true,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth:
                                    (diameter * 0.64).clamp(112.0, 152.0),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AppHandIcon(
                                    AppHandIconData.cairn,
                                    size: 16.0,
                                    color: palette.accentInk,
                                    fill: true,
                                  ),
                                  const SizedBox(width: 6.0),
                                  Flexible(
                                    child: Text(
                                      l.stoneAddedNote,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontFamily: AppTypography.fontHand,
                                        fontSize: 13.0,
                                        height: 1.25,
                                        color: palette.accentInk,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : _WristKeepPill(
                            palette: palette,
                            label: isSaved
                                ? l.actionSavedStone
                                : l.actionSaveStone,
                            isSaved: isSaved,
                            maxWidth: actionMaxWidth,
                            onTap: obs == null
                                ? null
                                : () => _handleKeep(state, isSaved),
                          ))
                  : const SizedBox.shrink(),
            ),
          ),
          SizedBox(height: bottomPad),
        ],
      ),
    );
  }

  Widget _buildMenu(
    BuildContext context, {
    required AppLocalizations l,
    required AppThemeExtension palette,
    required double diameter,
    required int stonesCount,
  }) {
    final rowWidth = (diameter * 0.74).clamp(132.0, 174.0);
    final topPad = diameter < 205.0 ? 12.0 : 14.0;

    return Column(
      children: [
        SizedBox(height: topPad),
        _WristClockText(label: _clockText, palette: palette),
        const SizedBox(height: 1.0),
        Text(
          l.appWordmark,
          style: TextStyle(
            fontFamily: AppTypography.fontHand,
            fontSize: 13.5,
            height: 1.2,
            color: palette.textMuted,
          ),
        ),
        const SizedBox(height: 6.0),
        Expanded(
          child: _WristScrollViewport(
            controller: _menuScrollController,
            palette: palette,
            diameter: diameter,
            child: SingleChildScrollView(
              controller: _menuScrollController,
              primary: false,
              padding: const EdgeInsets.only(bottom: 18.0),
              child: Center(
                child: Column(
                  children: [
                    _WristOptionButton(
                      width: rowWidth,
                      palette: palette,
                      icon: AppHandIcon(
                        AppHandIconData.cairn,
                        size: 16.0,
                        color: palette.text,
                      ),
                      label: '${l.tabStones} ($stonesCount)',
                      onTap: () => setState(() => _view = _WristView.stones),
                    ),
                    const SizedBox(height: 8.0),
                    _WristOptionButton(
                      width: rowWidth,
                      palette: palette,
                      icon: AppHandIcon(
                        AppHandIconData.person,
                        size: 16.0,
                        color: palette.text,
                      ),
                      label: l.tabSettings,
                      onTap: () => setState(() => _view = _WristView.settings),
                    ),
                    const SizedBox(height: 8.0),
                    _WristOptionButton(
                      width: rowWidth * 0.78,
                      palette: palette,
                      subtle: true,
                      icon: AppIcon(
                        AppIconData.back,
                        size: 15.0,
                        color: palette.textSecondary,
                      ),
                      label: l.tabToday,
                      onTap: () => setState(() => _view = _WristView.today),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStones(
    BuildContext context, {
    required AppStateController state,
    required AppLocalizations l,
    required AppThemeExtension palette,
    required double diameter,
  }) {
    final listWidth = (diameter * 0.72).clamp(124.0, 166.0);
    final stones = state.savedStones;

    return Column(
      children: [
        _WristBackHeader(
          diameter: diameter,
          palette: palette,
          title: l.tabStones,
          backLabel: l.actionBack,
          onBack: _handleBack,
        ),
        Expanded(
          child: stones.isEmpty
              ? Center(
                  child: SizedBox(
                    width: listWidth,
                    child: Text(
                      l.stonesEmptyState,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: AppTypography.fontHand,
                        fontSize: 14.0,
                        height: 1.45,
                        color: palette.textMuted,
                      ),
                    ),
                  ),
                )
              : _WristScrollViewport(
                  controller: _stonesScrollController,
                  palette: palette,
                  diameter: diameter,
                  child: ListView.separated(
                    controller: _stonesScrollController,
                    primary: false,
                    padding: EdgeInsets.fromLTRB(
                      (diameter - listWidth) / 2,
                      6.0,
                      (diameter - listWidth) / 2,
                      44.0,
                    ),
                    itemCount: stones.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 6.0),
                    itemBuilder: (context, index) {
                      final item = stones[index];
                      final obs = item.observation;
                      final title = _firstLinePreview(obs.content);
                      final date = _formatWristDate(
                        _observationDate(obs),
                        diameter,
                      );
                      return _WristStoneCard(
                        palette: palette,
                        title: title,
                        date: date,
                        onTap: () => setState(() {
                          _selectedStone = obs;
                          _view = _WristView.stoneDetail;
                        }),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildStoneDetail(
    BuildContext context, {
    required AppLocalizations l,
    required AppThemeExtension palette,
    required double diameter,
    required double textScale,
  }) {
    final obs = _selectedStone;
    if (obs == null) return const SizedBox.shrink();
    final stanzas = splitWristStanzas(obs.content);

    return _WristObservationReader(
      key: _detailReaderKey,
      diameter: diameter,
      palette: palette,
      dateLabel: _formatWristDate(_observationDate(obs), diameter),
      stanzas: stanzas,
      textScale: textScale,
      topLeadingAction: _WristBackHeader(
        diameter: diameter,
        palette: palette,
        title: _formatWristDate(
          _observationDate(obs),
          diameter,
          includeYear: false,
        ),
        backLabel: l.actionBack,
        onBack: _handleBack,
      ),
      bottomSlot: SizedBox(height: diameter < 205.0 ? 16.0 : 22.0),
    );
  }

  Widget _buildSettings(
    BuildContext context, {
    required AppLocalizations l,
    required AppThemeExtension palette,
    required double diameter,
    required ReadingPrefsController? prefs,
  }) {
    final rowWidth = (diameter * 0.78).clamp(136.0, 180.0);
    final sidePad = (diameter - rowWidth) / 2;
    final currentTheme = _effectiveThemeMode;
    final largeText = prefs?.largeText ?? false;
    final reminderOn = prefs?.reminderEnabled ?? false;
    final reminderHour = prefs?.reminderHour ?? 7;

    Widget sectionLabel(String text) {
      return Padding(
        padding: const EdgeInsets.only(top: 10.0, bottom: 6.0),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: AppTypography.fontHand,
            fontSize: 12.0,
            height: 1.25,
            color: palette.textMuted,
          ),
        ),
      );
    }

    return Column(
      children: [
        _WristBackHeader(
          diameter: diameter,
          palette: palette,
          title: l.tabSettings,
          backLabel: l.actionBack,
          onBack: _handleBack,
        ),
        Expanded(
          child: _WristScrollViewport(
            controller: _settingsScrollController,
            palette: palette,
            diameter: diameter,
            child: ListView(
              controller: _settingsScrollController,
              primary: false,
              padding: EdgeInsets.fromLTRB(sidePad, 0.0, sidePad, 44.0),
              children: [
              sectionLabel(l.settingsTextSizeLabel),
              _WristOptionButton(
                width: rowWidth,
                palette: palette,
                selected: !largeText,
                label: l.textSizeNormal,
                onTap: prefs == null ? null : () => prefs.setLargeText(false),
              ),
              const SizedBox(height: 6.0),
              _WristOptionButton(
                width: rowWidth,
                palette: palette,
                selected: largeText,
                label: l.textSizeLarge,
                onTap: prefs == null ? null : () => prefs.setLargeText(true),
              ),
              sectionLabel(l.settingsThemeLabel),
              for (final entry in <(AppThemeMode, String)>[
                (AppThemeMode.charcoal, l.themeCharcoal),
                (AppThemeMode.paper, l.themePaper),
                (AppThemeMode.clay, l.themeClay),
                (AppThemeMode.cotton, l.themeCotton),
              ]) ...[
                _WristOptionButton(
                  width: rowWidth,
                  palette: palette,
                  selected: currentTheme == entry.$1,
                  label: entry.$2,
                  onTap: () {
                    setState(() => _watchThemeOverride = entry.$1);
                    widget.readingPrefs?.markWatchThemeChosen();
                    widget.onThemeChanged?.call(entry.$1);
                  },
                ),
                const SizedBox(height: 6.0),
              ],
              sectionLabel(l.settingsReminderLabel),
              for (final option in <(int?, String)>[
                (null, l.reminderOff),
                (7, l.reminderTime7),
                (8, l.reminderTime8),
                (9, l.reminderTime9),
              ]) ...[
                _WristOptionButton(
                  width: rowWidth,
                  palette: palette,
                  selected: option.$1 == null
                      ? !reminderOn
                      : (reminderOn && reminderHour == option.$1),
                  label: option.$2,
                  onTap: widget.onReminderHourChanged == null
                      ? null
                      : () {
                          widget.onReminderHourChanged!(option.$1);
                        },
                ),
                const SizedBox(height: 6.0),
              ],
            ],
          ),
          ),
        ),
      ],
    );
  }
}

class _WristClockText extends StatelessWidget {
  final String label;
  final AppThemeExtension palette;

  const _WristClockText({required this.label, required this.palette});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      maxLines: 1,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontFamily: AppTypography.fontHand,
        fontSize: 10.5,
        height: 1.05,
        fontFeatures: const [FontFeature.tabularFigures()],
        color: palette.textMuted,
      ),
    );
  }
}

class _WristScrollViewport extends StatelessWidget {
  final ScrollController controller;
  final AppThemeExtension palette;
  final double diameter;
  final Widget child;

  const _WristScrollViewport({
    required this.controller,
    required this.palette,
    required this.diameter,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return ScrollbarTheme(
      data: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(
          palette.textMuted.withValues(alpha: 0.65),
        ),
        trackColor: WidgetStatePropertyAll(palette.hairline),
        thickness: const WidgetStatePropertyAll(2.5),
        radius: const Radius.circular(AppRadius.pill),
        minThumbLength: 18.0,
        mainAxisMargin: diameter * 0.08,
        crossAxisMargin: diameter * 0.04,
      ),
      child: Scrollbar(
        controller: controller,
        thumbVisibility: true,
        child: child,
      ),
    );
  }
}

class _WristObservationReader extends StatefulWidget {
  final double diameter;
  final AppThemeExtension palette;
  final String? clockLabel;
  final String dateLabel;
  final List<String> stanzas;
  final double textScale;
  final PageController? pageController;
  final int currentPage;
  final ValueChanged<int>? onPageChanged;
  final VoidCallback? onTapQuote;
  final String? quoteHint;
  final Widget? topLeadingAction;
  final Widget bottomSlot;

  const _WristObservationReader({
    super.key,
    required this.diameter,
    required this.palette,
    required this.dateLabel,
    required this.stanzas,
    required this.textScale,
    required this.bottomSlot,
    this.clockLabel,
    this.pageController,
    this.currentPage = 0,
    this.onPageChanged,
    this.onTapQuote,
    this.quoteHint,
    this.topLeadingAction,
  });

  @override
  State<_WristObservationReader> createState() =>
      _WristObservationReaderState();
}

class _WristObservationReaderState extends State<_WristObservationReader> {
  late int _localPage = widget.currentPage;
  late PageController _ownedPageController;
  final Map<int, ScrollController> _stanzaControllers = {};
  DateTime? _lastPageStepAt;

  PageController get _effectivePageController =>
      widget.pageController ?? _ownedPageController;

  ScrollController _controllerForPage(int index) {
    return _stanzaControllers.putIfAbsent(index, ScrollController.new);
  }

  bool handleRotaryScroll(double delta) {
    if (!mounted || delta == 0.0) return false;
    final activePage = (widget.pageController != null
            ? widget.currentPage
            : _localPage)
        .clamp(0, widget.stanzas.length - 1);
    final inner = _stanzaControllers[activePage];
    if (inner != null &&
        inner.hasClients &&
        inner.position.maxScrollExtent > 0) {
      final pos = inner.position;
      if ((delta > 0 && inner.offset < pos.maxScrollExtent) ||
          (delta < 0 && inner.offset > 0)) {
        inner.jumpTo((inner.offset + delta).clamp(0.0, pos.maxScrollExtent));
        return true;
      }
    }

    final pageCount = widget.stanzas.length;
    if (pageCount <= 1 || !_effectivePageController.hasClients) return false;

    final now = DateTime.now();
    if (_lastPageStepAt != null &&
        now.difference(_lastPageStepAt!) < const Duration(milliseconds: 200)) {
      return true;
    }

    final target = (activePage + (delta > 0 ? 1 : -1)).clamp(0, pageCount - 1);
    if (target == activePage) return false;
    _lastPageStepAt = now;
    _effectivePageController.animateToPage(
      target,
      duration: context.motion(AppMotion.quick),
      curve: AppMotion.standard,
    );
    return true;
  }

  @override
  void initState() {
    super.initState();
    _ownedPageController = PageController(initialPage: widget.currentPage);
  }

  @override
  void didUpdateWidget(covariant _WristObservationReader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pageController != null) {
      _localPage = widget.currentPage;
    }
  }

  @override
  void dispose() {
    _ownedPageController.dispose();
    for (final c in _stanzaControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final readingWidth = (widget.diameter * 0.81).clamp(116.0, 196.0);
    final topDateWidth = (widget.diameter * 0.60).clamp(96.0, 152.0);
    final topPad = widget.diameter < 205.0 ? 8.0 : 10.0;
    final pageCount = widget.stanzas.length;
    final activePage = (widget.pageController != null
            ? widget.currentPage
            : _localPage)
        .clamp(0, pageCount - 1);

    return Column(
      children: [
        if (widget.topLeadingAction != null)
          widget.topLeadingAction!
        else ...[
          SizedBox(height: topPad),
          if (widget.clockLabel != null) ...[
            _WristClockText(label: widget.clockLabel!, palette: widget.palette),
            const SizedBox(height: 1.0),
          ],
          SizedBox(
            width: topDateWidth,
            child: Text(
              widget.dateLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTypography.fontHand,
                fontSize: 12.0,
                height: 1.25,
                color: widget.palette.textMuted,
              ),
            ),
          ),
        ],
        Expanded(
          child: Semantics(
            container: true,
            label: '${activePage + 1} / $pageCount',
            child: PageView.builder(
              controller: _effectivePageController,
              scrollDirection: Axis.vertical,
              itemCount: pageCount,
              onPageChanged: (index) {
                setState(() => _localPage = index);
                widget.onPageChanged?.call(index);
              },
              itemBuilder: (context, index) {
                final stanzaController = _controllerForPage(index);
                return Semantics(
                  button: widget.onTapQuote != null,
                  hint: widget.onTapQuote != null ? widget.quoteHint : null,
                  label: widget.stanzas[index],
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: widget.onTapQuote,
                    child: Center(
                      child: SizedBox(
                        width: readingWidth,
                        child: _WristScrollViewport(
                          controller: stanzaController,
                          palette: widget.palette,
                          diameter: widget.diameter,
                          child: SingleChildScrollView(
                            controller: stanzaController,
                            primary: false,
                            padding: const EdgeInsets.symmetric(vertical: 4.0),
                            child: ExcludeSemantics(
                              child: Text(
                                widget.stanzas[index],
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: AppTypography.fontHand,
                                  fontSize: 16.0 * widget.textScale,
                                  height: 1.55,
                                  letterSpacing: 0.0,
                                  color: widget.palette.text,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        if (pageCount > 1)
          Padding(
            padding: const EdgeInsets.only(bottom: 4.0),
            child: ExcludeSemantics(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (int i = 0; i < pageCount; i++)
                    Container(
                      width: i == activePage ? 5.0 : 4.0,
                      height: i == activePage ? 5.0 : 4.0,
                      margin: const EdgeInsets.symmetric(horizontal: 3.0),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i == activePage
                            ? widget.palette.textSecondary
                            : widget.palette.textMuted.withValues(alpha: 0.45),
                      ),
                    ),
                ],
              ),
            ),
          ),
        widget.bottomSlot,
      ],
    );
  }
}

class _WristFocusableTap extends StatefulWidget {
  final String semanticLabel;
  final bool selected;
  final VoidCallback? onTap;
  final Widget Function(BuildContext context, bool focused, bool hovered)
      builder;

  const _WristFocusableTap({
    required this.semanticLabel,
    required this.onTap,
    required this.builder,
    this.selected = false,
  });

  @override
  State<_WristFocusableTap> createState() => _WristFocusableTapState();
}

class _WristFocusableTapState extends State<_WristFocusableTap> {
  bool _focused = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      selected: widget.selected,
      label: widget.semanticLabel,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor:
            enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        onShowHoverHighlight: (v) => setState(() => _hovered = v),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: widget.builder(context, _focused, _hovered),
        ),
      ),
    );
  }
}

class _WristStoneCard extends StatelessWidget {
  final AppThemeExtension palette;
  final String title;
  final String date;
  final VoidCallback onTap;

  const _WristStoneCard({
    required this.palette,
    required this.title,
    required this.date,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _WristFocusableTap(
      semanticLabel: '$title, $date',
      onTap: onTap,
      builder: (_, focused, hovered) => Container(
        constraints: const BoxConstraints(minHeight: 48.0),
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
        decoration: BoxDecoration(
          color: hovered ? palette.surfaceQuiet : palette.surface,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(
            color: focused ? palette.focusRing : palette.border,
            width: focused ? 2.0 : 1.0,
          ),
        ),
        child: ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppTypography.fontHand,
                  fontSize: 14.0,
                  height: 1.35,
                  color: palette.text,
                ),
              ),
              const SizedBox(height: 2.0),
              Text(
                date,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppTypography.fontHand,
                  fontSize: 11.0,
                  height: 1.2,
                  color: palette.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WristBackHeader extends StatelessWidget {
  final double diameter;
  final AppThemeExtension palette;
  final String title;
  final String backLabel;
  final VoidCallback onBack;

  const _WristBackHeader({
    required this.diameter,
    required this.palette,
    required this.title,
    required this.backLabel,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final width = (diameter * 0.70).clamp(120.0, 164.0);
    return Padding(
      padding: EdgeInsets.only(top: diameter < 205.0 ? 8.0 : 12.0),
      child: SizedBox(
        width: width,
        height: 48.0,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _WristFocusableTap(
              semanticLabel: backLabel,
              onTap: onBack,
              builder: (_, focused, hovered) => Container(
                width: 48.0,
                height: 48.0,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: hovered ? palette.surfaceQuiet : Colors.transparent,
                  border: focused
                      ? Border.all(color: palette.focusRing, width: 2.0)
                      : null,
                ),
                child: Center(
                  child: AppIcon(
                    AppIconData.back,
                    size: 16.0,
                    color: palette.textSecondary,
                  ),
                ),
              ),
            ),
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppTypography.fontHand,
                  fontSize: 14.0,
                  height: 1.25,
                  color: palette.text,
                ),
              ),
            ),
            const SizedBox(width: 12.0),
          ],
        ),
      ),
    );
  }
}

class _WristOptionButton extends StatelessWidget {
  final double width;
  final AppThemeExtension palette;
  final String label;
  final Widget? icon;
  final bool selected;
  final bool subtle;
  final VoidCallback? onTap;

  const _WristOptionButton({
    required this.width,
    required this.palette,
    required this.label,
    required this.onTap,
    this.icon,
    this.selected = false,
    this.subtle = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color fg = selected
        ? palette.accentInk
        : (subtle ? palette.textSecondary : palette.text);
    final Color bg = selected
        ? palette.surfaceClay
        : (subtle ? Colors.transparent : palette.surface);

    return _WristFocusableTap(
      semanticLabel: label,
      selected: selected,
      onTap: onTap,
      builder: (_, focused, hovered) => Container(
        width: width,
        constraints: const BoxConstraints(minHeight: 48.0),
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
        decoration: BoxDecoration(
          color: hovered && !selected ? palette.surfaceQuiet : bg,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(
            color: focused
                ? palette.focusRing
                : (selected
                      ? palette.accentInk
                      : (subtle ? palette.border : palette.borderStrong)),
            width: focused ? 2.0 : 1.0,
          ),
        ),
        child: ExcludeSemantics(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                icon!,
                const SizedBox(width: 8.0),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTypography.fontHand,
                    fontSize: 14.0,
                    height: 1.2,
                    color: fg,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WristKeepPill extends StatefulWidget {
  final AppThemeExtension palette;
  final String label;
  final bool isSaved;
  final double maxWidth;
  final VoidCallback? onTap;

  const _WristKeepPill({
    required this.palette,
    required this.label,
    required this.isSaved,
    required this.maxWidth,
    required this.onTap,
  });

  @override
  State<_WristKeepPill> createState() => _WristKeepPillState();
}

class _WristKeepPillState extends State<_WristKeepPill> {
  bool _focused = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final fg = widget.isSaved ? palette.accentInk : palette.text;

    return Semantics(
      button: true,
      toggled: widget.isSaved,
      label: widget.label,
      child: FocusableActionDetector(
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: 48.0,
              minHeight: 48.0,
              maxWidth: widget.maxWidth,
            ),
            child: Center(
              widthFactor: 1.0,
              heightFactor: 1.0,
              child: AnimatedScale(
                scale: _pressed ? 0.96 : 1.0,
                duration: context.motion(AppMotion.quick),
                child: AnimatedContainer(
                  duration: context.motion(AppMotion.quick),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14.0,
                    vertical: 9.0,
                  ),
                  decoration: BoxDecoration(
                    color: widget.isSaved
                        ? palette.surfaceClay
                        : palette.surface,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(
                      color: _focused
                          ? palette.focusRing
                          : (widget.isSaved
                                ? palette.accentInk
                                : palette.borderStrong),
                      width: _focused ? 2.0 : 1.0,
                    ),
                  ),
                  child: ExcludeSemantics(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppHandIcon(
                          AppHandIconData.bookmark,
                          size: 16.0,
                          color: fg,
                          fill: widget.isSaved,
                        ),
                        const SizedBox(width: 6.0),
                        Flexible(
                          child: Text(
                            widget.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: AppTypography.fontHand,
                              fontSize: 14.0,
                              height: 1.2,
                              color: fg,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
