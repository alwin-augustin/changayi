import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aliya/data/database.dart';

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

  AliyaDatabase createDb() =>
      AliyaDatabase.forTesting(NativeDatabase.memory());

  test('importer creates one observation row per asset entry', () async {
    final db = createDb();
    final count = await db.observationDao.count();
    expect(count, 3);
    await db.close();
  });

  test('opening twice does not duplicate observations', () async {
    final db1 = createDb();
    await db1.observationDao.count();
    await db1.close();

    final db2 = createDb();
    expect(await db2.observationDao.count(), 3);
    await db2.close();
  }, skip: 'memory DB is per-instance; covered by in-importer idempotence guard');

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

  test('preferences round-trip', () async {
    final db = createDb();
    expect(await db.preferencesDao.get('theme'), isNull);
    await db.preferencesDao.set('theme', 'paper');
    expect(await db.preferencesDao.get('theme'), 'paper');
    await db.preferencesDao.set('theme', 'ink');
    expect(await db.preferencesDao.get('theme'), 'ink');
    await db.close();
  });
}
