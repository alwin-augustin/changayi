import 'dart:convert';
import 'dart:typed_data';

import 'package:changayi/data/content_sync.dart';
import 'package:changayi/data/database.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late DateTime fakeTime;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler('flutter/assets', (message) async {
      final key = utf8.decode(message!.buffer.asUint8List());
      if (key == 'assets/content.json') {
        return ByteData.sublistView(
            Uint8List.fromList(utf8.encode('[]')));
      }
      return null;
    });
    db = AppDatabase.forTesting(NativeDatabase.memory());
    fakeTime = DateTime.utc(2026, 8, 4, 12, 0, 0);
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler('flutter/assets', null);
    await db.close();
  });

  ContentSyncService createService(
    http.Client client, {
    Duration minInterval = const Duration(hours: 6),
  }) {
    return ContentSyncService(
      db: db,
      client: client,
      contentUrl: 'https://example.com/content.json',
      minInterval: minInterval,
      clock: () => fakeTime,
    );
  }

  test('304 Not Modified returns correct status and does not update DB', () async {
    final client = MockClient((request) async {
      return http.Response('', 304);
    });

    final service = createService(client);
    final result = await service.sync();

    expect(result, isNotNull);
    expect(result!.status, SyncStatus.notModified);
    expect(result.entryCount, isNull);

    final count = await db.observationDao.count();
    expect(count, 0);
  });

  test('200 OK with valid JSON upserts data and saves ETag', () async {
    final client = MockClient((request) async {
      expect(request.headers['If-None-Match'], isNull);
      final body = jsonEncode([
        {
          'date': '2026-08-01',
          'category': 'Life',
          'content': 'Hello world',
          'tags': ['a', 'b']
        },
      ]);
      return http.Response(body, 200, headers: {'etag': 'W/"123"'});
    });

    final service = createService(client);
    final result = await service.sync();

    expect(result, isNotNull);
    expect(result!.status, SyncStatus.changed);
    expect(result.entryCount, 1);

    final count = await db.observationDao.count();
    expect(count, 1);
    
    final obs = await db.observationDao.getById('2026-08-01');
    expect(obs, isNotNull);
    expect(obs!.content, 'Hello world');
    expect(obs.category, 'Life');
    expect(obs.tags, 'a,b');

    final etag = await db.preferencesDao.get('content_etag');
    expect(etag, 'W/"123"');
  });

  test('sends ETag if previously saved', () async {
    await db.preferencesDao.set('content_etag', 'W/"old"');
    
    final client = MockClient((request) async {
      expect(request.headers['If-None-Match'], 'W/"old"');
      return http.Response('', 304);
    });

    final service = createService(client);
    await service.sync();
  });

  test('malformed JSON fails gracefully', () async {
    final client = MockClient((request) async {
      return http.Response('not json', 200);
    });

    final service = createService(client);
    final result = await service.sync();

    expect(result, isNotNull);
    expect(result!.status, SyncStatus.failed);
    expect(result.entryCount, isNull);
  });

  test('invalid schema fails gracefully (missing fields)', () async {
    final client = MockClient((request) async {
      final body = jsonEncode([
        {'date': '2026-08-01'} // missing category, content
      ]);
      return http.Response(body, 200);
    });

    final service = createService(client);
    final result = await service.sync();

    expect(result, isNotNull);
    expect(result!.status, SyncStatus.failed);
  });

  test('invalid date format fails gracefully', () async {
    final client = MockClient((request) async {
      final body = jsonEncode([
        {
          'date': '01-08-2026', // wrong format
          'category': 'Life',
          'content': 'Hello',
        }
      ]);
      return http.Response(body, 200);
    });

    final service = createService(client);
    final result = await service.sync();

    expect(result, isNotNull);
    expect(result!.status, SyncStatus.failed);
  });

  test('network error fails gracefully', () async {
    final client = MockClient((request) async {
      throw Exception('SocketException');
    });

    final service = createService(client);
    final result = await service.sync();

    expect(result, isNotNull);
    expect(result!.status, SyncStatus.failed);
  });

  test('throttling prevents frequent requests unless forced', () async {
    int requestCount = 0;
    final client = MockClient((request) async {
      requestCount++;
      return http.Response('', 304);
    });

    final service = createService(client, minInterval: const Duration(hours: 6));
    
    // First attempt -> goes through
    var result = await service.sync();
    expect(result, isNotNull);
    expect(requestCount, 1);

    // Advance time by 1 hour -> throttled
    fakeTime = fakeTime.add(const Duration(hours: 1));
    result = await service.sync();
    expect(result, isNull); // throttled
    expect(requestCount, 1);

    // Force -> goes through despite throttling
    result = await service.sync(force: true);
    expect(result, isNotNull);
    expect(requestCount, 2);

    // Advance time by 6 hours -> goes through
    fakeTime = fakeTime.add(const Duration(hours: 6));
    result = await service.sync();
    expect(result, isNotNull);
    expect(requestCount, 3);
  });
}
