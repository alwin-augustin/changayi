import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:changayi/data/database.dart';
import 'package:changayi/models/presentation.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _sampleContent = '''
[
  {"date": "2026-06-15", "category": "notice", "tags": ["a","b"], "content": "x"},
  {"date": "2026-06-16", "category": "perspective", "tags": ["c"], "content": "y"},
  {"date": "2026-06-17", "category": "relief", "tags": [], "content": "z"}
]
''';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    // Stub the assets/content.json bundle for onCreate.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler('flutter/assets', (message) async {
      final key = utf8.decode(message!.buffer.asUint8List());
      if (key == 'assets/content.json') {
        return ByteData.sublistView(
            Uint8List.fromList(utf8.encode(_sampleContent)));
      }
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler('flutter/assets', null);
  });

  AppDatabase createDb() =>
      AppDatabase.forTesting(NativeDatabase.memory(
        setup: (db) {
          db.execute('PRAGMA foreign_keys = ON');
        },
      ));

  test('importer creates one observation row per asset entry', () async {
    final db = createDb();
    final count = await db.observationDao.count();
    expect(count, 3);
    await db.close();
  });

  test('re-import is idempotent and additive (does not duplicate)', () async {
    final db = createDb();
    expect(await db.observationDao.count(), 3);

    // Re-running the import (as the v2 onUpgrade path does) must not duplicate
    // existing rows — insertOrIgnore keeps the count stable at 3.
    await db.importObservationsFromAssets();
    expect(await db.observationDao.count(), 3);
    await db.close();
  });

  test('re-import adds newly bundled observations to an existing DB', () async {
    final db = createDb();
    expect(await db.observationDao.count(), 3);

    // Simulate an app update that ships an extra observation in content.json.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler('flutter/assets', (message) async {
      final key = utf8.decode(message!.buffer.asUint8List());
      if (key == 'assets/content.json') {
        const grown = '''
[
  {"date": "2026-06-15", "category": "notice", "tags": ["a","b"], "content": "x"},
  {"date": "2026-06-16", "category": "perspective", "tags": ["c"], "content": "y"},
  {"date": "2026-06-17", "category": "relief", "tags": [], "content": "z"},
  {"date": "2026-06-18", "category": "notice", "tags": [], "content": "w"}
]
''';
        return ByteData.sublistView(Uint8List.fromList(utf8.encode(grown)));
      }
      return null;
    });
    // rootBundle caches loadString results per key; evict so the import sees
    // the grown content rather than the stub from setUp.
    rootBundle.evict('assets/content.json');

    await db.importObservationsFromAssets();
    expect(await db.observationDao.count(), 4);
    expect((await db.observationDao.getById('2026-06-18'))?.content, 'w');
    await db.close();
  });

  test('stone CRUD round-trips', () async {
    final db = createDb();
    await db.stoneDao.save('2026-06-15');
    expect(await db.stoneDao.exists('2026-06-15'), isTrue);
    final list = await db.stoneDao.list();
    expect(list.single.observation.content, 'x');

    await db.stoneDao.remove('2026-06-15');
    expect(await db.stoneDao.exists('2026-06-15'), isFalse);
    await db.close();
  });

  test('saved_stones rejects FK violation', () async {
    final db = createDb();
    // observation id "9999-01-01" was not imported.
    expect(
      () => db.stoneDao.save('9999-01-01'),
      throwsA(isA<Exception>()),
    );
    await db.close();
  });

  test('note CRUD round-trips', () async {
    final db = createDb();
    final iso = DateTime.now().toUtc().toIso8601String();
    await db.noteDao.create(NoteRow(
      id: 'n1',
      observationId: null,
      content: 'hello',
      createdAt: iso,
      updatedAt: iso,
    ));
    final list = await db.noteDao.list();
    expect(list.single.id, 'n1');
    expect(list.single.content, 'hello');

    await db.noteDao.deleteById('n1');
    expect(await db.noteDao.list(), isEmpty);
    await db.close();
  });

  test('asset import includes presentation column', () async {
    final db = createDb();
    final row = await db.observationDao.getById('2026-06-15');
    expect(row, isNotNull);
    expect(row!.presentation, isNull);

    final obs = PresentationMetadata.fromJson(null);
    expect(obs.family, PresentationMetadata.fallback.family);
    expect(obs.density, PresentationMetadata.fallback.density);
    await db.close();
  });

  test('presentation column exists in current schema', () async {
    final db = createDb();
    final rows = await db.observationDao.getAll();
    expect(rows, isNotEmpty);
    for (final row in rows) {
      expect(row.presentation, isNull);
    }
    await db.close();
  });

  test('preferences round-trip', () async {
    final db = createDb();
    expect(await db.preferencesDao.get('theme'), isNull);
    await db.preferencesDao.set('theme', 'paper');
    expect(await db.preferencesDao.get('theme'), 'paper');
    await db.preferencesDao.set('theme', 'ink');
    expect(await db.preferencesDao.get('theme'), 'ink');
    await db.close();
  });

  test('upsertObservationsFromAssets refreshes text while keeping saved stones',
      () async {
    final db = createDb();
    await db.stoneDao.save('2026-06-15');

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler('flutter/assets', (message) async {
      final key = utf8.decode(message!.buffer.asUint8List());
      if (key == 'assets/content.json') {
        const refreshed = '''
[
  {"date": "2026-06-15", "category": "smile", "tags": ["tea"], "content": "x-updated"},
  {"date": "2026-06-16", "category": "perspective", "tags": ["c"], "content": "y"}
]
''';
        return ByteData.sublistView(Uint8List.fromList(utf8.encode(refreshed)));
      }
      return null;
    });
    rootBundle.evict('assets/content.json');

    await db.upsertObservationsFromAssets();
    final updated = await db.observationDao.getById('2026-06-15');
    expect(updated?.content, 'x-updated');
    expect(updated?.category, 'smile');
    expect(updated?.tags, 'tea');

    final stones = await db.stoneDao.list();
    expect(stones.single.stone.observationId, '2026-06-15');
    expect(stones.single.observation.content, 'x-updated');
    await db.close();
  });
}
