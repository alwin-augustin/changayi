import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:aliya/l10n/app_localizations.dart';
import 'theme/theme_controller.dart';
import 'theme/tokens.dart';
import 'components/core/aliya_hand_icon.dart';
import 'components/navigation/aliya_tab_bar.dart';
import 'screens/today_screen.dart';
import 'screens/kallukal_screen.dart';
import 'screens/notes_screen.dart';
import 'screens/settings_screen.dart';
import 'state/app_state.dart';
import 'repositories/aliya_repository.dart';
import 'data/database.dart';
import 'utils/notification_service.dart';

/// Set to true via --dart-define=ALIYA_DEVICE_FRAME=true to wrap the app in
/// a fake iPhone frame on web/desktop. Off by default so layouts stay native.
const bool _kDeviceFrameEnabled =
    bool.fromEnvironment('ALIYA_DEVICE_FRAME', defaultValue: false);

bool get _isDesktopOrWebHost =>
    kIsWeb ||
    defaultTargetPlatform == TargetPlatform.macOS ||
    defaultTargetPlatform == TargetPlatform.windows;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().init();
  runApp(const AliyaApp());
}

class AliyaApp extends StatefulWidget {
  const AliyaApp({super.key});

  @override
  State<AliyaApp> createState() => _AliyaAppState();
}

class _AliyaAppState extends State<AliyaApp> {
  final ThemeController _themeController = ThemeController();
  late final AliyaDatabase _database;
  late final AppStateController _appStateController;

  @override
  void initState() {
    super.initState();
    _database = AliyaDatabase();
    _appStateController =
        AppStateController(repository: DriftAliyaRepository(_database));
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
            title: 'അളിയാ',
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
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final duration = reduceMotion ? Duration.zero : AliyaMotion.dur;

    final tabs = <Widget>[
      TodayScreen(onSettings: _goToSettings),
      const KallukalScreen(),
      const NotesScreen(),
      SettingsScreen(
        themeMode: widget.themeController.themeMode,
        onThemeChanged: widget.themeController.setThemeMode,
      ),
    ];

    final body = AnimatedSwitcher(
      duration: duration,
      switchInCurve: AliyaMotion.easeOut,
      switchOutCurve: AliyaMotion.easeOut,
      transitionBuilder: (child, anim) =>
          FadeTransition(opacity: anim, child: child),
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topCenter,
        children: [
          ...previous,
          ?current,
        ],
      ),
      child: KeyedSubtree(
        key: ValueKey(_tabIndex),
        child: IndexedStack(index: _tabIndex, children: tabs),
      ),
    );

    return Scaffold(
      body: SafeArea(bottom: false, child: body),
      bottomNavigationBar: AliyaTabBar(
        currentIndex: _tabIndex,
        onTap: _onTabChanged,
        onCenter: () => _onTabChanged(0),
        items: [
          AliyaTabBarItem(label: l.tabToday, icon: AliyaHandIconData.sprout),
          AliyaTabBarItem(label: l.tabStones, icon: AliyaHandIconData.cairn),
          AliyaTabBarItem(label: l.tabNotes, icon: AliyaHandIconData.book),
          AliyaTabBarItem(label: l.tabSettings, icon: AliyaHandIconData.person),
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
