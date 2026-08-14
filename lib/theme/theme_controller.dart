import 'package:flutter/material.dart';
import '../utils/analytics_service.dart';
import 'tokens.dart';

/// Themes are physical writing surfaces, not colour palettes.
enum AppThemeMode { paper, clay, cotton, charcoal }

/// The small persistence seam the theme needs. Keeping it here lets the
/// controller remain independent of Drift while production uses PreferencesDao.
abstract interface class ThemePreferenceStore {
  Future<String?> getThemeMode();
  Future<void> setThemeMode(String mode);
}

class ThemeController extends ChangeNotifier {
  final ThemePreferenceStore? _preferences;
  final AnalyticsService _analytics;
  AppThemeMode _themeMode = AppThemeMode.paper;
  bool _disposed = false;

  ThemeController({
    ThemePreferenceStore? preferences,
    AnalyticsService analytics = const NoOpAnalyticsService(),
  })  : _preferences = preferences,
        _analytics = analytics;

  AppThemeMode get themeMode => _themeMode;

  /// Restores the previously selected writing surface before the app appears.
  Future<void> load() async {
    final stored = await _preferences?.getThemeMode();
    final restored = AppThemeMode.values.where((mode) => mode.name == stored);
    if (restored.isEmpty || _themeMode == restored.first) return;

    _themeMode = restored.first;
    if (!_disposed) notifyListeners();
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    if (_themeMode != mode) {
      _themeMode = mode;
      notifyListeners();
      _analytics.themeChanged(theme: mode.name);
      await _preferences?.setThemeMode(mode.name);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  ThemeData get themeData {
    final AppThemeExtension extension;
    final Brightness brightness;

    switch (_themeMode) {
      case AppThemeMode.paper:
        extension = AppThemeExtension.paper;
        brightness = Brightness.light;
        break;
      case AppThemeMode.clay:
        extension = AppThemeExtension.clay;
        brightness = Brightness.light;
        break;
      case AppThemeMode.cotton:
        extension = AppThemeExtension.cotton;
        brightness = Brightness.light;
        break;
      case AppThemeMode.charcoal:
        extension = AppThemeExtension.charcoal;
        brightness = Brightness.dark;
        break;
    }

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: extension.bg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: extension.accent,
        brightness: brightness,
        surface: extension.bg,
      ),
      extensions: [extension],
      // No SnackBar theme: Material SnackBars are out of vocabulary.
      // Transient confirmations are margin notes (showMarginNote).
    );
  }
}
