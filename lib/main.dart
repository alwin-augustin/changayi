import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:aliya/l10n/app_localizations.dart';
import 'theme/theme_controller.dart';
import 'components/core/aliya_icon.dart';
import 'components/navigation/aliya_tab_bar.dart';
import 'screens/today_screen.dart';
import 'screens/kallukal_screen.dart';
import 'screens/notes_screen.dart';
import 'screens/settings_screen.dart';
import 'state/app_state.dart';
import 'repositories/aliya_repository.dart';

import 'utils/notification_service.dart';

void main() async {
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
  late final AppStateController _appStateController;

  @override
  void initState() {
    super.initState();
    _appStateController = AppStateController(repository: StaticAliyaRepository());
    
    // Request permissions and schedule daily notification
    NotificationService().requestPermissions().then((_) {
      NotificationService().scheduleDailySevenAMNotification();
    });
  }

  @override
  void dispose() {
    _themeController.dispose();
    _appStateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _themeController,
      builder: (context, _) {
        Widget app = AppStateProvider(
          controller: _appStateController,
          child: MaterialApp(
            title: 'അളിയാ',
            theme: _themeController.themeData,
            debugShowCheckedModeBanner: false,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('ml'),
            home: MainScreen(themeController: _themeController),
          ),
        );

        // Add a device frame for web/desktop to match index.html
        if (kIsWeb || defaultTargetPlatform == TargetPlatform.macOS || defaultTargetPlatform == TargetPlatform.windows) {
          app = DeviceFrame(child: app);
        }

        return app;
      },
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

  void _onTabChanged(int index) {
    setState(() => _tabIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    switch (_tabIndex) {
      case 0:
        body = TodayScreen(
          onSettings: () => _onTabChanged(3),
        );
        break;
      case 1:
        body = const KallukalScreen();
        break;
      case 2:
        body = const NotesScreen();
        break;
      case 3:
      default:
        body = SettingsScreen(
          themeMode: widget.themeController.themeMode,
          onThemeChanged: widget.themeController.setThemeMode,
        );
        break;
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: body,
      ),
      bottomNavigationBar: AliyaTabBar(
        currentIndex: _tabIndex,
        onTap: _onTabChanged,
        items: [
          AliyaTabBarItem(label: AppLocalizations.of(context)!.tabToday, icon: AliyaIconData.home),
          AliyaTabBarItem(label: AppLocalizations.of(context)!.tabStones, icon: AliyaIconData.stones),
          AliyaTabBarItem(label: AppLocalizations.of(context)!.tabNotes, icon: AliyaIconData.pencil),
          AliyaTabBarItem(label: AppLocalizations.of(context)!.tabSettings, icon: AliyaIconData.smile),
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
            BoxShadow(color: Colors.black.withValues(alpha: 0.12), offset: const Offset(0, 16), blurRadius: 48),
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
                data: MediaQueryData(
                  size: const Size(390, 844),
                  padding: const EdgeInsets.only(top: 47.0, bottom: 34.0),
                  devicePixelRatio: 3.0,
                ),
                child: child,
              ),
              // Fake Notch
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
