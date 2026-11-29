import 'package:drift/drift.dart';

import '../database.dart';
import '../tables.dart';
import '../../state/reading_prefs.dart';
import '../../theme/theme_controller.dart';
import '../../utils/notification_primer.dart';

part 'preferences_dao.g.dart';

@DriftAccessor(tables: [Preferences])
class PreferencesDao extends DatabaseAccessor<AppDatabase>
    with _$PreferencesDaoMixin
    implements
        ThemePreferenceStore,
        NotificationPromptStore,
        ReadingPreferencesStore {
  static const _themeModeKey = 'theme_mode';
  static const _notificationPromptKey = 'notification_prompt';

  PreferencesDao(super.db);

  @override
  Future<String?> get(String key) async {
    final row = await (select(preferences)..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  @override
  Future<void> set(String key, String value) {
    return into(preferences).insertOnConflictUpdate(
      PreferencesCompanion.insert(key: key, value: value),
    );
  }

  @override
  Future<String?> getThemeMode() => get(_themeModeKey);

  @override
  Future<void> setThemeMode(String mode) => set(_themeModeKey, mode);

  @override
  Future<String?> getNotificationPrompt() => get(_notificationPromptKey);

  @override
  Future<void> setNotificationPrompt(String value) =>
      set(_notificationPromptKey, value);
}
