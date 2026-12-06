import 'package:flutter/foundation.dart';

/// Persistence seam for reading comfort, morning reminder hour, and one-time
/// onboarding hints. Implemented by PreferencesDao in production.
abstract interface class ReadingPreferencesStore {
  Future<String?> get(String key);
  Future<void> set(String key, String value);
}

/// Holds reader comfort and reminder settings without crowding ThemeController.
class ReadingPrefsController extends ChangeNotifier {
  static const _largeTextKey = 'reading_large_text';
  static const _typewriterKey = 'reading_typewriter';
  static const _reminderHourKey = 'daily_reminder_hour';
  static const _firstStoneHintKey = 'first_stone_hint_seen';
  static const _watchThemeChosenKey = 'watch_theme_chosen';

  final ReadingPreferencesStore? _store;
  bool _disposed = false;

  bool _largeText = false;
  bool _typewriterEnabled = true;
  int _reminderHour = 7;
  bool _reminderEnabled = false;
  bool _firstStoneHintSeen = false;
  bool _watchThemeChosen = false;

  ReadingPrefsController({ReadingPreferencesStore? store}) : _store = store;

  bool get largeText => _largeText;
  double get fontScaleMultiplier => _largeText ? 1.16 : 1.0;
  bool get typewriterEnabled => _typewriterEnabled;
  int get reminderHour => _reminderHour;
  bool get reminderEnabled => _reminderEnabled;
  bool get firstStoneHintSeen => _firstStoneHintSeen;
  bool get watchThemeChosen => _watchThemeChosen;

  Future<void> load() async {
    final store = _store;
    if (store == null) return;

    final largeRaw = await store.get(_largeTextKey);
    final typeRaw = await store.get(_typewriterKey);
    final hourRaw = await store.get(_reminderHourKey);
    final hintRaw = await store.get(_firstStoneHintKey);
    final watchThemeRaw = await store.get(_watchThemeChosenKey);

    _largeText = largeRaw == 'true';
    _typewriterEnabled = typeRaw != 'false';
    if (hourRaw == 'off') {
      _reminderEnabled = false;
    } else if (hourRaw != null) {
      final parsed = int.tryParse(hourRaw);
      if (parsed != null && (parsed == 7 || parsed == 8 || parsed == 9)) {
        _reminderHour = parsed;
        _reminderEnabled = true;
      }
    }
    _firstStoneHintSeen = hintRaw == 'true';
    _watchThemeChosen = watchThemeRaw == 'true';

    if (!_disposed) notifyListeners();
  }

  Future<void> setLargeText(bool value) async {
    if (_largeText == value) return;
    _largeText = value;
    if (!_disposed) notifyListeners();
    await _store?.set(_largeTextKey, value.toString());
  }

  Future<void> setTypewriterEnabled(bool value) async {
    if (_typewriterEnabled == value) return;
    _typewriterEnabled = value;
    if (!_disposed) notifyListeners();
    await _store?.set(_typewriterKey, value.toString());
  }

  Future<void> setReminder({required bool enabled, int? hour}) async {
    final nextHour = hour ?? _reminderHour;
    if (_reminderEnabled == enabled && _reminderHour == nextHour) return;
    _reminderEnabled = enabled;
    _reminderHour = nextHour;
    if (!_disposed) notifyListeners();
    await _store?.set(_reminderHourKey, enabled ? '$nextHour' : 'off');
  }

  Future<void> markFirstStoneHintSeen() async {
    if (_firstStoneHintSeen) return;
    _firstStoneHintSeen = true;
    await _store?.set(_firstStoneHintKey, 'true');
  }

  Future<void> markWatchThemeChosen() async {
    if (_watchThemeChosen) return;
    _watchThemeChosen = true;
    if (!_disposed) notifyListeners();
    await _store?.set(_watchThemeChosenKey, 'true');
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
