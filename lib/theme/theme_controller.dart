import 'package:flutter/material.dart';
import 'tokens.dart';

/// Themes are physical writing surfaces, not colour palettes.
enum AppThemeMode { paper, clay, cotton, charcoal }

class ThemeController extends ChangeNotifier {
  AppThemeMode _themeMode = AppThemeMode.paper;

  AppThemeMode get themeMode => _themeMode;

  void setThemeMode(AppThemeMode mode) {
    if (_themeMode != mode) {
      _themeMode = mode;
      notifyListeners();
    }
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
