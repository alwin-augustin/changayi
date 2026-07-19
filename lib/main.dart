import 'package:animations/animations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:changayi/l10n/app_localizations.dart';
import 'theme/theme_controller.dart';
import 'theme/tokens.dart';
import 'components/core/app_hand_icon.dart';
import 'components/motion/motion_coordinator.dart';
import 'components/motion/motion_scope.dart';
import 'components/motion/paper_page_turn.dart';
import 'components/motion/paper_scroll_behavior.dart';
import 'components/navigation/app_tab_bar.dart';
import 'components/patterns/surface_texture.dart';
import 'screens/today_screen.dart';
import 'screens/kallukal_screen.dart';
import 'screens/notes_screen.dart';
import 'screens/settings_screen.dart';
import 'state/app_state.dart';
import 'repositories/app_repository.dart';
import 'components/patterns/notification_prime_sheet.dart';
import 'data/database.dart';
import 'utils/notification_primer.dart';
import 'utils/notification_service.dart';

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

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().init();
  final database = AppDatabase();
  final themeController = ThemeController(
    preferences: database.preferencesDao,
  );
  await themeController.load();
  runApp(AppApp(database: database, themeController: themeController));
}

class AppApp extends StatefulWidget {
  final AppDatabase database;
  final ThemeController themeController;

  const AppApp({
    super.key,
    required this.database,
    required this.themeController,
  });

  @override
  State<AppApp> createState() => _AppAppState();
}

class _AppAppState extends State<AppApp> {
  late final AppStateController _appStateController;
  late final NotificationPrimer _notificationPrimer;

  @override
  void initState() {
    super.initState();
    _appStateController = AppStateController(
      repository: DriftAppRepository(widget.database),
    );
    _notificationPrimer = NotificationPrimer(
      store: widget.database.preferencesDao,
    );
  }

  @override
  void dispose() {
    widget.themeController.dispose();
    _appStateController.dispose();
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
            home: MainScreen(
              themeController: widget.themeController,
              notificationPrimer: _notificationPrimer,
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

  /// When null (tests), the notification flow is skipped entirely.
  final NotificationPrimer? notificationPrimer;

  const MainScreen({
    super.key,
    required this.themeController,
    this.notificationPrimer,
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      AppStateProvider.of(context).refreshForCurrentDay();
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
        // Let today's page land before asking for anything.
        await Future<void>.delayed(const Duration(seconds: 2));
        if (!mounted) return;
        final wants = await showNotificationPrimeSheet(context);
        // Barrier dismiss (null) records nothing — offer again next launch.
        if (wants == true) {
          await primer.accept();
          await _requestAndSchedule();
        } else if (wants == false) {
          await primer.decline();
        }
    }
  }

  Future<void> _requestAndSchedule() async {
    if (!mounted) return;
    final l = AppLocalizations.of(context)!;
    final svc = NotificationService();
    final granted = await svc.requestPermissions();
    if (!granted) return;
    await svc.scheduleDaily7AM(
      title: l.notificationTitle,
      body: l.notificationBody,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Schedule once localizations are available; fire-and-forget is fine,
    // failures are logged inside NotificationService.
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensureNotifications());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stonesPulse.dispose();
    super.dispose();
  }

  void _onTabChanged(int index) {
    if (index == _tabIndex) return;
    setState(() {
      // Track direction so the page turns the way the hand moved.
      _tabTurnedBack = index < _tabIndex;
      _tabIndex = index;
    });
  }

  void _goToSettings() => _onTabChanged(3);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    final tabs = <Widget>[
      TodayScreen(onSettings: _goToSettings),
      const KallukalScreen(),
      const NotesScreen(),
      SettingsScreen(
        themeMode: widget.themeController.themeMode,
        onThemeChanged: widget.themeController.setThemeMode,
      ),
    ];

    // Turn — switching tabs slides one sheet of paper over another (10dp,
    // fade), reversing direction when moving back through the tabs. Only
    // the active screen is mounted; an unsaved, in-progress note draft is
    // not expected to survive leaving the tab.
    final body = PageTransitionSwitcher(
      duration: context.motion(AppMotion.reading),
      reverse: _tabTurnedBack,
      transitionBuilder: paperPageTurn,
      child: KeyedSubtree(
        key: ValueKey<int>(_tabIndex),
        child: tabs[_tabIndex],
      ),
    );

    return MotionCoordinatorScope(
      stonesTabIconKey: _stonesTabIconKey,
      stonesPulse: _stonesPulse,
      child: Scaffold(
        body: SafeArea(bottom: false, child: body),
        bottomNavigationBar: AppTabBar(
          currentIndex: _tabIndex,
          onTap: _onTabChanged,
          pulseIndex: 1,
          pulseItemKey: _stonesTabIconKey,
          pulse: _stonesPulse,
          items: [
            AppTabBarItem(label: l.tabToday, icon: AppHandIconData.sprout),
            AppTabBarItem(label: l.tabStones, icon: AppHandIconData.cairn),
            AppTabBarItem(label: l.tabNotes, icon: AppHandIconData.book),
            AppTabBarItem(label: l.tabSettings, icon: AppHandIconData.person),
          ],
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
