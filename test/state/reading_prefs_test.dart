import 'package:flutter_test/flutter_test.dart';

import 'package:changayi/state/reading_prefs.dart';

class _MemoryPrefsStore implements ReadingPreferencesStore {
  final Map<String, String> values;
  _MemoryPrefsStore([Map<String, String>? initial])
      : values = Map<String, String>.from(initial ?? const {});

  @override
  Future<String?> get(String key) async => values[key];

  @override
  Future<void> set(String key, String value) async {
    values[key] = value;
  }
}

void main() {
  test('ReadingPrefsController defaults and persistence round-trip', () async {
    final store = _MemoryPrefsStore();
    final ctrl = ReadingPrefsController(store: store);

    expect(ctrl.largeText, isFalse);
    expect(ctrl.fontScaleMultiplier, 1.0);
    expect(ctrl.typewriterEnabled, isTrue);
    expect(ctrl.reminderHour, 7);
    expect(ctrl.reminderEnabled, isFalse);
    expect(ctrl.firstStoneHintSeen, isFalse);
    expect(ctrl.watchThemeChosen, isFalse);

    await ctrl.setLargeText(true);
    await ctrl.setTypewriterEnabled(false);
    await ctrl.setReminder(enabled: true, hour: 8);
    await ctrl.markFirstStoneHintSeen();
    await ctrl.markWatchThemeChosen();
    ctrl.dispose();

    final reloaded = ReadingPrefsController(store: store);
    await reloaded.load();
    expect(reloaded.largeText, isTrue);
    expect(reloaded.fontScaleMultiplier, 1.16);
    expect(reloaded.typewriterEnabled, isFalse);
    expect(reloaded.reminderEnabled, isTrue);
    expect(reloaded.reminderHour, 8);
    expect(reloaded.firstStoneHintSeen, isTrue);
    expect(reloaded.watchThemeChosen, isTrue);

    await reloaded.setReminder(enabled: false);
    expect(reloaded.reminderEnabled, isFalse);
    expect(store.values['daily_reminder_hour'], 'off');
    reloaded.dispose();
  });

  test('ReadingPrefsController ignores unknown reminder hours on load',
      () async {
    final store = _MemoryPrefsStore({'daily_reminder_hour': '11'});
    final ctrl = ReadingPrefsController(store: store);
    await ctrl.load();

    expect(ctrl.reminderEnabled, isFalse);
    expect(ctrl.reminderHour, 7);
    ctrl.dispose();
  });
}
