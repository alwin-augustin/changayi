import 'package:flutter/material.dart';
import 'tokens.dart';

enum AliyaThemeMode { paper, day, night }

class ThemeController extends ChangeNotifier {
  AliyaThemeMode _themeMode = AliyaThemeMode.paper;

  AliyaThemeMode get themeMode => _themeMode;

  void setThemeMode(AliyaThemeMode mode) {
    if (_themeMode != mode) {
      _themeMode = mode;
      notifyListeners();
    }
  }

  ThemeData get themeData {
    final AliyaThemeExtension extension;
    final Brightness brightness;

    switch (_themeMode) {
      case AliyaThemeMode.paper:
        extension = AliyaThemeExtension.paper;
        brightness = Brightness.light;
        break;
      case AliyaThemeMode.day:
        extension = AliyaThemeExtension.day;
        brightness = Brightness.light;
        break;
      case AliyaThemeMode.night:
        extension = AliyaThemeExtension.night;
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
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: extension.inkFill,
        contentTextStyle: TextStyle(
          color: extension.textOnInk,
          fontFamily: 'Manjari',
          fontSize: 15,
          fontWeight: FontWeight.w400,
        ),
        actionTextColor: extension.accentSoft,
        showCloseIcon: true,
        closeIconColor: extension.textOnInk.withValues(alpha: 0.6),
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12.0)),
        ),
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      ),
    );
  }
}
