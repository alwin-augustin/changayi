import 'dart:async';

import 'package:animations/animations.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:changayi/l10n/app_localizations.dart';
import 'firebase_options.dart';
import 'theme/layout_tokens.dart';
import 'theme/theme_controller.dart';
import 'theme/tokens.dart';
import 'components/core/app_hand_icon.dart';
import 'components/motion/motion_coordinator.dart';
import 'components/motion/motion_scope.dart';
import 'components/motion/paper_page_turn.dart';
import 'components/motion/paper_scroll_behavior.dart';
import 'components/motion/stone_drift.dart';
import 'components/navigation/app_navigation_rail.dart';
import 'components/navigation/app_tab_bar.dart';
import 'components/patterns/surface_texture.dart';
import 'screens/today_screen.dart';
import 'screens/kallukal_screen.dart';
import 'screens/notes_screen.dart';
import 'screens/settings_screen.dart';
import 'state/app_state.dart';
import 'state/note_draft.dart';
import 'state/reading_prefs.dart';
import 'repositories/app_repository.dart';
import 'components/motion/margin_note.dart';
import 'components/patterns/notification_prime_sheet.dart';
import 'data/content_sync.dart';
import 'data/database.dart';
import 'models/observation.dart';
import 'utils/analytics_service.dart';
import 'utils/dev_seeder.dart';
import 'utils/home_widget_service.dart';
import 'utils/notification_primer.dart';
import 'utils/notification_service.dart';
import 'wrist/wrist_shell.dart';

/// Set to true via --dart-define=APP_DEVICE_FRAME=true to wrap the app in
/// a fake iPhone frame on web/desktop. Off by default so layouts stay native.
const bool _kDeviceFrameEnabled = bool.fromEnvironment(
  'APP_DEVICE_FRAME',
  defaultValue: false,
);

bool get _isDesktopOrWebHost =>
    kIsWeb ||
    defaultTargetPlatform == TargetPlatform.macOS ||
    defaultTargetPlatform == TargetPlatform.windows;

/// Hosted content feed.
const String _kContentUrl =
    'https://changayiapp.web.app/content.json';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppLayout.detectWatchHardware();
  await NotificationService().init();

  // Firebase powers content sync + anonymous analytics. The bundled
  // firebase_options.dart may still be a placeholder, so a failed init must
  // never crash startup — the app simply runs without sync/analytics.
  FirebaseAnalytics? firebaseAnalytics;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    firebaseAnalytics = FirebaseAnalytics.instance;
  } catch (e) {
    if (kDebugMode) debugPrint('Firebase init failed, running without: $e');
  }
  final AnalyticsService analytics = firebaseAnalytics == null
      ? const NoOpAnalyticsService()
      : FirebaseAnalyticsService(firebaseAnalytics);

  final database = AppDatabase();
  if (kDebugMode) {
    // Test data is a development convenience — never run it against a real
    // installation: seeding clears saved stones and plants placeholder rows.
    await seedDevData(database);
  } else {
    // v1.3.x releases shipped the seeder to production; existing installs
    // still carry its rows. Scrub them on every release launch.
    await removeDevSeedData(database);
  }
  final themeController = ThemeController(
    preferences: database.preferencesDao,
    analytics: analytics,
  );
  await themeController.load();
  final readingPrefs = ReadingPrefsController(store: database.preferencesDao);
  await readingPrefs.load();
  runApp(AppApp(
    database: database,
    themeController: themeController,
    readingPrefs: readingPrefs,
    analytics: analytics,
    firebaseAnalytics: firebaseAnalytics,
  ));
}

class AppApp extends StatefulWidget {
  final AppDatabase database;
  final ThemeController themeController;
  final ReadingPrefsController? readingPrefs;
  final AnalyticsService analytics;

  /// Non-null only when Firebase initialised; drives the route observer.
  final FirebaseAnalytics? firebaseAnalytics;

  const AppApp({
    super.key,
    required this.database,
    required this.themeController,
    this.readingPrefs,
    this.analytics = const NoOpAnalyticsService(),
    this.firebaseAnalytics,
  });

  @override
  State<AppApp> createState() => _AppAppState();
}

class _AppAppState extends State<AppApp> {
  late final AppStateController _appStateController;
  late final NotificationPrimer _notificationPrimer;
  late final ContentSyncService _syncService;

  @override
  void initState() {
    super.initState();
    _syncService = ContentSyncService(
      db: widget.database,
      client: http.Client(),
      contentUrl: _kContentUrl,
    );
    _appStateController = AppStateController(
      repository: DriftAppRepository(widget.database),
      syncService: _syncService,
      analytics: widget.analytics,
    );
    _notificationPrimer = NotificationPrimer(
      store: widget.database.preferencesDao,
    );
  }

  @override
  void dispose() {
    widget.themeController.dispose();
    widget.readingPrefs?.dispose();
    _appStateController.dispose();
    _syncService.close();
    widget.database.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateProvider(
      controller: _appStateController,
      child: ListenableBuilder(
        listenable: widget.themeController,
        builder: (context, _) {
          Widget app = MaterialApp(
            title: 'ചങ്ങായി',
            theme: widget.themeController.themeData,
            // Theme change is a cross-dissolve — one sheet of paper
            // becoming another, never a flash.
            themeAnimationDuration: AppMotion.slow,
            themeAnimationCurve: AppMotion.standard,
            scrollBehavior: const PaperScrollBehavior(),
            debugShowCheckedModeBanner: false,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('ml'),
            navigatorObservers: [
              if (widget.firebaseAnalytics != null)
                FirebaseAnalyticsObserver(
                  analytics: widget.firebaseAnalytics!,
                ),
            ],
            home: MainScreen(
              themeController: widget.themeController,
              readingPrefs: widget.readingPrefs,
              notificationPrimer: _notificationPrimer,
              analytics: widget.analytics,
            ),
            // The grain of the writing surface, over every screen and
            // sheet — what makes a theme feel like its material.
            builder: (context, child) {
              final app = widget.themeController.themeData.app;
              return Stack(
                textDirection: TextDirection.ltr,
                children: [
                  ?child,
                  SurfaceTextureOverlay(
                    mode: widget.themeController.themeMode,
                    ink: app.text,
                    // On charcoal the "light" is chalk (pale ink); on the
                    // light surfaces it's the brighter sheet colour.
                    light:
                        widget.themeController.themeMode == AppThemeMode.charcoal
                        ? app.text
                        : app.bgElevated,
                  ),
                ],
              );
            },
          );
          if (_kDeviceFrameEnabled && _isDesktopOrWebHost) {
            app = DeviceFrame(child: app);
          }
          return app;
        },
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  final ThemeController themeController;
  final ReadingPrefsController? readingPrefs;

  /// When null (tests), the notification flow is skipped entirely.
  final NotificationPrimer? notificationPrimer;

  final AnalyticsService analytics;

  const MainScreen({
    super.key,
    required this.themeController,
    this.readingPrefs,
    this.notificationPrimer,
    this.analytics = const NoOpAnalyticsService(),
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with WidgetsBindingObserver {
  int _tabIndex = 0;
  bool _tabTurnedBack = false;
  bool _scheduledNotifications = false;

  /// Anchors for the signature save-a-stone drift (see stone_drift.dart).
  final GlobalKey _stonesTabIconKey = GlobalKey();
  final ValueNotifier<bool> _stonesPulse = ValueNotifier<bool>(false);
  final NoteDraftController _noteDraft = NoteDraftController();
  AppStateController? _observedAppState;
  bool _wasLoadingObservations = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.analytics.appOpen();
    HomeWidgetService.checkAndTrackWidgetLaunch(widget.analytics);
    NotificationService().setTapHandler(_handleNotificationTap);
  }

  void _handleNotificationTap(String? payload) {
    final date = (payload != null && payload.isNotEmpty)
        ? payload
        : Observation.formatDate(DateTime.now());
    widget.analytics.notifOpened(date: date);
    if (mounted) {
      AppStateProvider.read(context).refreshForCurrentDay();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.analytics.appOpen();
      AppStateProvider.read(context).refreshForCurrentDay();
      if (_scheduledNotifications) {
        unawaited(_rescheduleIfEnabled());
      }
    }
  }

  /// Never fires the OS permission dialog cold — on Android 13+ it is
  /// effectively one-shot, and a cold denial would kill the 7 AM loop for
  /// good. First launch stays quiet; afterwards an in-app sheet asks first,
  /// and only an explicit yes reaches the OS.
  Future<void> _ensureNotifications() async {
    if (_scheduledNotifications) return;
    // Runs from a post-frame callback; bail if the widget is already gone.
    if (!mounted) return;
    _scheduledNotifications = true;

    final primer = widget.notificationPrimer;
    if (primer == null) return;

    switch (await primer.decide()) {
      case NotificationPrimeDecision.stayQuiet:
        return;
      case NotificationPrimeDecision.schedule:
        await _requestAndSchedule();
      case NotificationPrimeDecision.offer:
        // Never overlay the phone modal sheet onto a watch surface.
        if (AppLayout.isWatch(context)) return;
        // Let today's page land before asking for anything.
        await Future<void>.delayed(const Duration(seconds: 2));
        if (!mounted) return;
        final wants = await showNotificationPrimeSheet(context);
        // Barrier dismiss (null) records nothing — offer again next launch.
        if (wants == true) {
          await primer.accept();
          await widget.readingPrefs?.setReminder(enabled: true, hour: 7);
          await _requestAndSchedule();
        } else if (wants == false) {
          await primer.decline();
        }
    }
  }

  String _notificationPreviewBodyFor(
    Observation? observation,
    AppLocalizations l,
  ) {
    final content = observation?.content;
    if (content == null) return l.notificationBody;
    for (final raw in content.split('\n')) {
      final line = raw.trim();
      if (line.isEmpty || line == 'ചങ്ങായി,') continue;
      return line;
    }
    return l.notificationBody;
  }

  List<ScheduledDailyReminder> _buildUpcomingReminders(
    AppStateController appState,
    AppLocalizations l,
  ) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final items = <ScheduledDailyReminder>[];
    for (int i = 0; i < NotificationService.maxUpcomingDays; i++) {
      final date = today.add(Duration(days: i));
      final obs = appState.observationForDate(date);
      if (obs == null) return const [];
      items.add(
        ScheduledDailyReminder(
          date: date,
          title: l.notificationTitle,
          body: _notificationPreviewBodyFor(obs, l),
          payload: Observation.formatDate(date),
        ),
      );
    }
    return items;
  }

  Future<void> _scheduleReminders(int hour) async {
    if (!mounted) return;
    final l = AppLocalizations.of(context)!;
    final appState = AppStateProvider.read(context);
    final svc = NotificationService();
    final items = _buildUpcomingReminders(appState, l);
    if (items.isNotEmpty) {
      await svc.scheduleUpcomingDaily(hour: hour, items: items);
      return;
    }
    // Observations are still loading; set a temporary fallback until
    // _onAppStateChanged replaces it with resolved per-day messages.
    final fallbackObs = appState.currentObservation;
    await svc.scheduleDailyAt(
      hour: hour,
      title: l.notificationTitle,
      body: _notificationPreviewBodyFor(fallbackObs, l),
      payload: Observation.formatDate(DateTime.now()),
    );
  }

  Future<void> _rescheduleIfEnabled() async {
    if (!mounted) return;
    final prefs = widget.readingPrefs;
    if (prefs == null || !prefs.reminderEnabled) return;
    final primer = widget.notificationPrimer;
    if (primer != null && await primer.decide() != NotificationPrimeDecision.schedule) {
      return;
    }
    await _scheduleReminders(prefs.reminderHour);
  }

  Future<void> _requestAndSchedule({int? explicitHour}) async {
    if (!mounted) return;
    final prefs = widget.readingPrefs;
    if (explicitHour == null && prefs != null && !prefs.reminderEnabled) {
      // Honor explicit opt-out in Settings if user switched reminder off.
      final hour = prefs.reminderHour;
      if (hour != 7) return;
      // If reminderEnabled is still false only because initial load predated it,
      // enable at 7 AM once accepted.
      await prefs.setReminder(enabled: true, hour: 7);
    }
    if (!mounted) return;
    final svc = NotificationService();
    final granted = await svc.requestPermissions();
    widget.analytics.notificationPermission(granted: granted);
    if (!granted) return;
    await _scheduleReminders(explicitHour ?? prefs?.reminderHour ?? 7);
  }

  Future<void> _onReminderHourChanged(int? hour) async {
    final prefs = widget.readingPrefs;
    if (prefs == null) return;
    final svc = NotificationService();
    if (hour == null) {
      await prefs.setReminder(enabled: false);
      await svc.cancelDailyReminder();
      return;
    }
    if (!mounted) return;
    final l = AppLocalizations.of(context)!;
    final granted = await svc.requestPermissions();
    widget.analytics.notificationPermission(granted: granted);
    if (!granted) {
      if (mounted) {
        showMarginNote(context, text: l.notifPermissionDeniedNote);
      }
      return;
    }
    await widget.notificationPrimer?.accept();
    await prefs.setReminder(enabled: true, hour: hour);
    await _scheduleReminders(hour);
  }

  void _onAppStateChanged() {
    final state = _observedAppState;
    if (state == null || state.isLoading) return;
    if (_wasLoadingObservations) {
      _wasLoadingObservations = false;
      if (_scheduledNotifications) {
        unawaited(_rescheduleIfEnabled());
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final appState = AppStateProvider.read(context);
    if (!identical(_observedAppState, appState)) {
      _observedAppState?.removeListener(_onAppStateChanged);
      _observedAppState = appState;
      _wasLoadingObservations = appState.isLoading;
      appState.addListener(_onAppStateChanged);
    }
    // Schedule once localizations are available; fire-and-forget is fine,
    // failures are logged inside NotificationService.
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensureNotifications());
  }

  @override
  void dispose() {
    NotificationService().setTapHandler(null);
    _observedAppState?.removeListener(_onAppStateChanged);
    WidgetsBinding.instance.removeObserver(this);
    cancelStoneDriftPulse();
    HomeWidgetService.disposeWidgetClickListener();
    _stonesPulse.dispose();
    _noteDraft.dispose();
    super.dispose();
  }

  void _onTabChanged(int index) {
    if (index == _tabIndex) return;
    setState(() {
      // Track direction so the page turns the way the hand moved.
      _tabTurnedBack = index < _tabIndex;
      _tabIndex = index;
    });
    // Tabs aren't routes, so the FirebaseAnalyticsObserver never sees them.
    widget.analytics.tabSelected(tab: _tabNames[index]);
  }

  static const _tabNames = ['today', 'stones', 'notes', 'settings'];

  void _goToSettings() => _onTabChanged(3);

  @override
  Widget build(BuildContext context) {
    if (AppLayout.isWatch(context)) {
      return WristShell(
        analytics: widget.analytics,
        themeMode: widget.themeController.themeMode,
        onThemeChanged: widget.themeController.setThemeMode,
        readingPrefs: widget.readingPrefs,
        onReminderHourChanged: _onReminderHourChanged,
      );
    }

    final l = AppLocalizations.of(context)!;

    final isTablet = AppLayout.isRailShell(context);
    final prefs = widget.readingPrefs;
    Widget buildBody() {
      final tabs = <Widget>[
        TodayScreen(
          onSettings: _goToSettings,
          analytics: widget.analytics,
          readingPrefs: prefs,
        ),
        const KallukalScreen(),
        NotesScreen(draftController: _noteDraft),
        SettingsScreen(
          themeMode: widget.themeController.themeMode,
          onThemeChanged: widget.themeController.setThemeMode,
          readingPrefs: prefs,
          onReminderHourChanged: _onReminderHourChanged,
        ),
      ];

      // Turn — switching tabs slides one sheet of paper over another (10dp,
      // fade), reversing direction when moving back through the tabs. On
      // rail shells the turn matches the vertical rail axis.
      return PageTransitionSwitcher(
        duration: context.motion(AppMotion.reading),
        reverse: _tabTurnedBack,
        transitionBuilder: (child, primaryAnimation, secondaryAnimation) =>
            paperPageTurn(
          child,
          primaryAnimation,
          secondaryAnimation,
          vertical: isTablet,
        ),
        child: KeyedSubtree(
          key: ValueKey<int>(_tabIndex),
          child: tabs[_tabIndex],
        ),
      );
    }

    final body = prefs == null
        ? buildBody()
        : ListenableBuilder(
            listenable: prefs,
            builder: (context, _) => buildBody(),
          );
    final navItems = [
      AppTabBarItem(label: l.tabToday, icon: AppHandIconData.sprout),
      AppTabBarItem(label: l.tabStones, icon: AppHandIconData.cairn),
      AppTabBarItem(label: l.tabNotes, icon: AppHandIconData.book),
      AppTabBarItem(label: l.tabSettings, icon: AppHandIconData.person),
    ];

    return MotionCoordinatorScope(
      stonesTabIconKey: _stonesTabIconKey,
      stonesPulse: _stonesPulse,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: isTablet
              ? Row(
                  children: [
                    AppNavigationRail(
                      currentIndex: _tabIndex,
                      onTap: _onTabChanged,
                      pulseIndex: 1,
                      pulseItemKey: _stonesTabIconKey,
                      pulse: _stonesPulse,
                      items: navItems,
                    ),
                    Expanded(child: body),
                  ],
                )
              : body,
        ),
        bottomNavigationBar: isTablet
            ? null
            : AppTabBar(
                currentIndex: _tabIndex,
                onTap: _onTabChanged,
                pulseIndex: 1,
                pulseItemKey: _stonesTabIconKey,
                pulse: _stonesPulse,
                items: navItems,
              ),
      ),
    );
  }
}

class DeviceFrame extends StatelessWidget {
  final Widget child;

  const DeviceFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE7E0D1),
      alignment: Alignment.center,
      child: Container(
        width: 390.0,
        height: 844.0,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(46.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              offset: const Offset(0, 16),
              blurRadius: 48,
            ),
            const BoxShadow(color: Color(0xFF16130F), spreadRadius: 11),
            const BoxShadow(color: Color(0xFF2C2620), spreadRadius: 12),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(46.0),
          child: Stack(
            textDirection: TextDirection.ltr,
            children: [
              MediaQuery(
                data: const MediaQueryData(
                  size: Size(390, 844),
                  padding: EdgeInsets.only(top: 47.0, bottom: 34.0),
                  devicePixelRatio: 3.0,
                ),
                child: child,
              ),
              Align(
                alignment: Alignment.topCenter,
                child: Container(
                  margin: const EdgeInsets.only(top: 10),
                  width: 122,
                  height: 31,
                  decoration: BoxDecoration(
                    color: const Color(0xFF16130F),
                    borderRadius: BorderRadius.circular(18.0),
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
