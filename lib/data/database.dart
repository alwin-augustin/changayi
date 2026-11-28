// To regenerate database.g.dart:
//   dart run build_runner build --delete-conflicting-outputs
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/presentation.dart';
import 'tables.dart';
import 'daos/observation_dao.dart';
import 'daos/stone_dao.dart';
import 'daos/note_dao.dart';
import 'daos/preferences_dao.dart';

part 'database.g.dart';

const _kMigratedFromPrefsKey = 'migrated_from_prefs_v1';
const _kLegacyStonesKey = 'saved_stones';
const _kLegacyNotesKey = 'notes';

@DriftDatabase(
  tables: [Observations, SavedStones, Notes, Preferences],
  daos: [ObservationDao, StoneDao, NoteDao, PreferencesDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_observation_date ON observations(publish_date)');
          await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_notes_created ON notes(created_at)');
          await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_notes_observation ON notes(observation_id)');
          await _importObservationsFromAssets();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await _importObservationsFromAssets();
          }
          if (from < 3) {
            await m.addColumn(observations, observations.presentation);
            await _backfillPresentationFromAssets();
          }
          if (from < 4) {
            // Import the 365-day bundled feed for existing installs. Additive:
            // saved stones keep their original observation rows.
            await _importObservationsFromAssets();
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
          // Only attempt the prefs migration on first DB creation. If the DB
          // is ever wiped (uninstall/reinstall), prefs are gone too, so this
          // remains correct without firing on every cold start.
          if (details.wasCreated) {
            await _migrateFromSharedPreferences();
          }
        },
      );

  /// Re-run the bundled-observation import. Exposed for the upgrade path and
  /// tests; safe to call repeatedly (see [_importObservationsFromAssets]).
  @visibleForTesting
  Future<void> importObservationsFromAssets() => _importObservationsFromAssets();

  /// Import bundled observations into SQLite.
  ///
  /// Additive and idempotent: every entry is inserted with
  /// [InsertMode.insertOrIgnore], so re-running this (on first create or on a
  /// schema upgrade) adds only genuinely new observations and leaves existing
  /// rows — including any the user has saved as stones — untouched.
  Future<void> _importObservationsFromAssets() async {
    final String raw;
    try {
      raw = await rootBundle.loadString('assets/content.json');
    } catch (e) {
      if (kDebugMode) {
        debugPrint('AppDatabase: could not load assets/content.json: $e');
      }
      return;
    }

    final List<dynamic> entries;
    try {
      entries = jsonDecode(raw) as List<dynamic>;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('AppDatabase: failed to parse content.json: $e');
      }
      return;
    }

    await batch((b) {
      for (final entry in entries.whereType<Map<String, dynamic>>()) {
        final date = entry['date'] as String?;
        final content = entry['content'] as String?;
        final category = entry['category'] as String?;
        if (date == null || content == null || category == null) continue;

        final tagList = entry['tags'];
        final tags = tagList is List
            ? tagList.whereType<String>().join(',')
            : null;

        final presentationJson =
            tryEncodePresentationJson(entry['presentation'] as Map<String, dynamic>?);

        b.insert(
          observations,
          ObservationsCompanion.insert(
            id: date,
            publishDate: date,
            content: content,
            category: category,
            tags: Value(tags),
            createdAt: date,
            updatedAt: date,
            presentation: Value(presentationJson),
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
    });
  }

  Future<void> _backfillPresentationFromAssets() async {
    final String raw;
    try {
      raw = await rootBundle.loadString('assets/content.json');
    } catch (e) {
      return;
    }

    final List<dynamic> entries;
    try {
      entries = jsonDecode(raw) as List<dynamic>;
    } catch (e) {
      return;
    }

    for (final entry in entries.whereType<Map<String, dynamic>>()) {
      final date = entry['date'] as String?;
      if (date == null) continue;

      final presentationJson =
          tryEncodePresentationJson(entry['presentation'] as Map<String, dynamic>?);

      await (update(observations)
            ..where((t) => t.id.equals(date)))
          .write(ObservationsCompanion(presentation: Value(presentationJson)));
    }
  }

  /// One-time migration of legacy SharedPreferences blobs into SQLite.
  /// Idempotence: writes a preferences row on success; bails if already set.
  Future<void> _migrateFromSharedPreferences() async {
    final already = await (select(preferences)
          ..where((t) => t.key.equals(_kMigratedFromPrefsKey)))
        .getSingleOrNull();
    if (already != null) return;

    SharedPreferences prefs;
    try {
      prefs = await SharedPreferences.getInstance();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('AppDatabase: SharedPreferences unavailable: $e');
      }
      return;
    }

    final stonesRaw = prefs.getString(_kLegacyStonesKey);
    final notesRaw = prefs.getString(_kLegacyNotesKey);

    if (stonesRaw == null && notesRaw == null) {
      await _markPrefsMigrated();
      return;
    }

    try {
      if (stonesRaw != null) await _migrateLegacyStones(stonesRaw);
      if (notesRaw != null) await _migrateLegacyNotes(notesRaw);

      // Mark migrated BEFORE clearing prefs. If we crash between the marker
      // and the prefs.remove() calls, next launch sees marker=present and
      // bails out — leaving the now-redundant prefs blobs in place, which
      // is harmless. The opposite order would risk losing prefs without
      // confirming the SQLite-side write succeeded.
      await _markPrefsMigrated();
      await prefs.remove(_kLegacyStonesKey);
      await prefs.remove(_kLegacyNotesKey);
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('AppDatabase: prefs migration failed: $e\n$st');
      }
    }
  }

  Future<void> _migrateLegacyStones(String raw) async {
    final list = jsonDecode(raw);
    if (list is! List) return;

    // Defensive: dedupe by id (legacy shape allowed duplicates in theory).
    final seen = <String>{};
    await batch((b) {
      for (final item in list.whereType<Map<String, dynamic>>()) {
        final id = item['id'] as String?;
        final date = item['date'] as String? ?? id;
        if (id == null || date == null) continue;
        if (!seen.add(id)) continue;

        // insertOrIgnore drops two cases: PK collisions (already handled by
        // the `seen` dedupe above) and FK violations (orphan stones whose
        // observation was removed from content.json). Both are silent on
        // purpose — see the migrator test.
        b.insert(
          savedStones,
          SavedStonesCompanion.insert(
            observationId: id,
            savedAt: date,
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
    });
  }

  Future<void> _migrateLegacyNotes(String raw) async {
    final list = jsonDecode(raw);
    if (list is! List) return;

    await batch((b) {
      for (final item in list.whereType<Map<String, dynamic>>()) {
        final id = item['id'] as String?;
        final oldContent = item['content'] as String? ?? '';
        if (id == null) continue;

        final oldTitle = item['title'] as String? ?? '';
        final firstLine = oldContent.split('\n').first.trim();
        // Preserve title only when it carries info not already in content.
        final mergedContent =
            (oldTitle.isNotEmpty && oldTitle.replaceAll('…', '').trim() != firstLine)
                ? '$oldTitle\n\n$oldContent'
                : oldContent;

        final date = item['date'] as String? ??
            DateTime.now().toUtc().toIso8601String();

        b.insert(
          notes,
          NotesCompanion.insert(
            id: id,
            content: mergedContent,
            createdAt: date,
            updatedAt: date,
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
    });
  }

  Future<void> _markPrefsMigrated() async {
    await into(preferences).insertOnConflictUpdate(
      PreferencesCompanion.insert(
        key: _kMigratedFromPrefsKey,
        value: 'true',
      ),
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'app.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
