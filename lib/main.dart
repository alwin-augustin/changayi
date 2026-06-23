import 'package:animations/animations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:app/l10n/app_localizations.dart';
import 'theme/theme_controller.dart';
import 'theme/tokens.dart';
import 'components/core/app_hand_icon.dart';
import 'components/navigation/app_tab_bar.dart';
import 'screens/today_screen.dart';
import 'screens/kallukal_screen.dart';
import 'screens/notes_screen.dart';
import 'screens/settings_screen.dart';
import 'state/app_state.dart';
import 'repositories/app_repository.dart';
import 'data/database.dart';
import 'utils/notification_service.dart';

/// Set to true via --dart-define=APP_DEVICE_FRAME=true to wrap the app in
/// a fake iPhone frame on web/desktop. Off by default so layouts stay native.
const bool _kDeviceFrameEnabled =
    bool.fromEnvironment('APP_DEVICE_FRAME', defaultValue: false);

bool get _isDesktopOrWebHost =>
    kIsWeb ||
    defaultTargetPlatform == TargetPlatform.macOS ||
    defaultTargetPlatform == TargetPlatform.windows;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().init();
  runApp(const AppApp());
}

class AppApp extends StatefulWidget {
  const AppApp({super.key});

  @override
  State<AppApp> createState() => _AppAppState();
}

class _AppAppState extends State<AppApp> {
  final ThemeController _themeController = ThemeController();
  late final AppDatabase _database;
  late final AppStateController _appStateController;

  @override
  void initState() {
    super.initState();
    _database = AppDatabase();
    _appStateController =
        AppStateController(repository: DriftAppRepository(_database));
  }

  @override
  void dispose() {
    _themeController.dispose();
    _appStateController.dispose();
    _database.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateProvider(
      controller: _appStateController,
      child: ListenableBuilder(
        listenable: _themeController,
        builder: (context, _) {
          Widget app = MaterialApp(
            title: 'ചങ്ങായി',
            theme: _themeController.themeData,
            debugShowCheckedModeBanner: false,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('ml'),
            home: MainScreen(themeController: _themeController),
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

  const MainScreen({super.key, required this.themeController});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _tabIndex = 0;
  bool _scheduledNotifications = false;

  void _onTabChanged(int index) {
    if (index == _tabIndex) return;
    setState(() => _tabIndex = index);
  }

  void _goToSettings() => _onTabChanged(3);

  Future<void> _ensureNotifications() async {
    if (_scheduledNotifications) return;
    // Runs from a post-frame callback; bail if the widget is already gone.
    if (!mounted) return;
    _scheduledNotifications = true;

    final l = AppLocalizations.of(context)!;
    final svc = NotificationService();
    final granted = await svc.requestPermissions();
    if (!granted) return;
    await svc.scheduleDaily7AM(title: l.notificationTitle, body: l.notificationBody);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Schedule once localizations are available; fire-and-forget is fine,
    // failures are logged inside NotificationService.
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensureNotifications());
  }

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

    final reduceMotion = MediaQuery.of(context).disableAnimations;

    // Bottom-nav destinations have no spatial order, so they cross-fade
    // (fade-through) rather than slide — Material's canonical, subtle
    // transition for top-level tabs. Fading *through* the shared surface colour
    // avoids the washed-out flash of an overlapping opacity cross-fade. Only
    // the active screen is mounted; an unsaved, in-progress note draft is not
    // expected to survive leaving the tab.
    final body = PageTransitionSwitcher(
      duration: reduceMotion ? Duration.zero : AppMotion.dur,
      transitionBuilder: (child, primaryAnimation, secondaryAnimation) =>
          FadeThroughTransition(
        animation: primaryAnimation,
        secondaryAnimation: secondaryAnimation,
        child: child,
      ),
      child: KeyedSubtree(
        key: ValueKey<int>(_tabIndex),
        child: tabs[_tabIndex],
      ),
    );

    return Scaffold(
      body: SafeArea(bottom: false, child: body),
      bottomNavigationBar: AppTabBar(
        currentIndex: _tabIndex,
        onTap: _onTabChanged,
        onCenter: () => _onTabChanged(0),
        items: [
          AppTabBarItem(label: l.tabToday, icon: AppHandIconData.sprout),
          AppTabBarItem(label: l.tabStones, icon: AppHandIconData.cairn),
          AppTabBarItem(label: l.tabNotes, icon: AppHandIconData.book),
          AppTabBarItem(label: l.tabSettings, icon: AppHandIconData.person),
        ],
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
                blurRadius: 48),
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
