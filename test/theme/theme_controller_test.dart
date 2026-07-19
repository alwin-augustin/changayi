import 'package:flutter_test/flutter_test.dart';

import 'package:changayi/theme/theme_controller.dart';

class _FakeThemePreferences implements ThemePreferenceStore {
  String? value;

  _FakeThemePreferences([this.value]);

  @override
  Future<String?> getThemeMode() async => value;

  @override
  Future<void> setThemeMode(String mode) async {
    value = mode;
  }
}

void main() {
  test('restores and persists the selected theme mode', () async {
    final preferences = _FakeThemePreferences('charcoal');
    final controller = ThemeController(preferences: preferences);

    await controller.load();
    expect(controller.themeMode, AppThemeMode.charcoal);

    await controller.setThemeMode(AppThemeMode.clay);
    expect(preferences.value, 'clay');
    controller.dispose();
  });

  test('uses paper when the stored theme is missing or invalid', () async {
    final controller = ThemeController(
      preferences: _FakeThemePreferences('unknown'),
    );

    await controller.load();
    expect(controller.themeMode, AppThemeMode.paper);
    controller.dispose();
  });
}
