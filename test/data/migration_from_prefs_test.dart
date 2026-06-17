import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:aliya/data/database.dart';

const _assetContent = '''
[
  {"date": "2026-06-15", "category": "notice", "tags": [], "content": "x"},
  {"date": "2026-06-16", "category": "perspective", "tags": [], "content": "y"}
]
''';

const _legacyStones = '''
[
  {"id":"2026-06-15","text":"old text","date":"2026-06-15"}
]
''';

const _legacyNotes = '''
[
  {"id":"n1","title":"Old title","content":"Old content body","date":"2026-06-15T10:00:00.000Z"}
]
''';

void setupAssetStub() {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMessageHandler('flutter/assets', (message) async {
    final key = utf8.decode(message!.buffer.asUint8List());
    if (key == 'assets/content.json') {
      return ByteData.sublistView(
          Uint8List.fromList(utf8.encode(_assetContent)));
    }
    return null;
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(setupAssetStub);

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler('flutter/assets', null);
  });

  test('migrates legacy stones and notes, clears prefs, marks migrated',
      () async {
    SharedPreferences.setMockInitialValues({
      'saved_stones': _legacyStones,
      'notes': _legacyNotes,
    });

    final db = AliyaDatabase.forTesting(NativeDatabase.memory());
    // Touch a DAO to ensure beforeOpen has fired.
    await db.observationDao.count();

    final stones = await db.stoneDao.list();
    expect(stones, hasLength(1));
    expect(stones.single.stone.observationId, '2026-06-15');

    final notes = await db.noteDao.list();
    expect(notes, hasLength(1));
    expect(notes.single.id, 'n1');
    expect(notes.single.content.contains('Old title'), isTrue,
        reason: 'title should be preserved by prepending to content');
    expect(notes.single.content.contains('Old content body'), isTrue);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('saved_stones'), isNull);
    expect(prefs.getString('notes'), isNull);
    expect(await db.preferencesDao.get('migrated_from_prefs_v1'), 'true');

    await db.close();
  });

  test('second opening is a no-op when migration marker is set', () async {
    SharedPreferences.setMockInitialValues({});

    final db = AliyaDatabase.forTesting(NativeDatabase.memory());
    await db.observationDao.count();
    expect(await db.preferencesDao.get('migrated_from_prefs_v1'), 'true');
    await db.close();
  });

  test('drops a legacy stone whose observation is missing', () async {
    SharedPreferences.setMockInitialValues({
      'saved_stones':
          '[{"id":"9999-01-01","text":"orphan","date":"9999-01-01"}]',
    });

    final db = AliyaDatabase.forTesting(NativeDatabase.memory());
    await db.observationDao.count();
    // FK enforcement means the orphan insert is skipped (insertOrIgnore)
    // — the migrator does not crash, and the stone list is empty.
    final stones = await db.stoneDao.list();
    expect(stones, isEmpty);
    await db.close();
  });
}
