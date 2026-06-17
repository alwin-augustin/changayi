import 'package:drift/drift.dart';

import '../database.dart';
import '../tables.dart';

part 'preferences_dao.g.dart';

@DriftAccessor(tables: [Preferences])
class PreferencesDao extends DatabaseAccessor<AliyaDatabase>
    with _$PreferencesDaoMixin {
  PreferencesDao(super.db);

  Future<String?> get(String key) async {
    final row = await (select(preferences)..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  Future<void> set(String key, String value) {
    return into(preferences).insertOnConflictUpdate(
      PreferencesCompanion.insert(key: key, value: value),
    );
  }
}
