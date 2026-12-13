import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:changayi/theme/theme_controller.dart';
import 'package:changayi/theme/tokens.dart';

double _contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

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

  test('all surfaces keep readable contrast and proper tonal ordering', () {
    const surfaces = [
      AppThemeExtension.paper,
      AppThemeExtension.clay,
      AppThemeExtension.cotton,
      AppThemeExtension.charcoal,
    ];

    for (final s in surfaces) {
      expect(_contrastRatio(s.text, s.bg), greaterThanOrEqualTo(10.0));
      expect(_contrastRatio(s.textSecondary, s.bg), greaterThanOrEqualTo(5.5));
      expect(_contrastRatio(s.textMuted, s.bg), greaterThanOrEqualTo(4.5));
      expect(
        _contrastRatio(s.textMuted, s.surfaceQuiet),
        greaterThanOrEqualTo(4.5),
      );
      expect(_contrastRatio(s.accentInk, s.bg), greaterThanOrEqualTo(4.5));
      expect(
        _contrastRatio(s.accentInk, s.accentWash),
        greaterThanOrEqualTo(4.5),
      );
    }

    // Clay textSecondary and textMuted remain distinctly stepped.
    expect(
      _contrastRatio(
        AppThemeExtension.clay.textSecondary,
        AppThemeExtension.clay.textMuted,
      ),
      greaterThanOrEqualTo(1.2),
    );

    // Charcoal surfaces ascend monotonically: bg < surfaceQuiet < surface < bgElevated.
    const c = AppThemeExtension.charcoal;
    expect(c.bg.computeLuminance(), lessThan(c.surfaceQuiet.computeLuminance()));
    expect(
      c.surfaceQuiet.computeLuminance(),
      lessThan(c.surface.computeLuminance()),
    );
    expect(
      c.surface.computeLuminance(),
      lessThan(c.bgElevated.computeLuminance()),
    );
  });
}
