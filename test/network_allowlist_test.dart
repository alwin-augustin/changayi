import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('release Android manifest declares INTERNET permission', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml');
    expect(
      manifest.existsSync(),
      isTrue,
      reason: 'Release manifest must exist',
    );
    expect(
      manifest.readAsStringSync(),
      contains('android.permission.INTERNET'),
      reason: 'The release app must declare INTERNET for content sync.',
    );
  });

  test('network and analytics imports follow the allowlist', () {
    const networkBanned = <String>[
      "package:http/",
      "package:http_parser/",
      "package:dio/",
      "package:chopper/",
      "dart:io' show HttpClient",
      'dart:io" show HttpClient',
      "HttpClient(",
      "WebSocket(",
      "Socket.connect",
      "package:web_socket_channel/",
      "package:grpc/",
    ];

    const firebaseBanned = <String>[
      "package:firebase_core/",
      "package:firebase_analytics/",
    ];

    final libDir = Directory('lib');
    expect(libDir.existsSync(), isTrue, reason: 'lib/ must exist');

    final offenders = <String>[];
    for (final entity in libDir.listSync(recursive: true)) {
      if (entity is! File) continue;
      if (!entity.path.endsWith('.dart')) continue;

      final contents = entity.readAsStringSync();
      final isNetworkAllowed = entity.path.endsWith('content_sync.dart') || 
          entity.path.endsWith('main.dart');
      final isFirebaseAllowed = entity.path.endsWith('firebase_options.dart') ||
          entity.path.endsWith('analytics_service.dart') ||
          entity.path.endsWith('main.dart');

      if (!isNetworkAllowed) {
        for (final needle in networkBanned) {
          if (contents.contains(needle)) {
            offenders.add('${entity.path}: banned network import "$needle"');
          }
        }
      }

      if (!isFirebaseAllowed) {
        for (final needle in firebaseBanned) {
          if (contents.contains(needle)) {
            offenders.add('${entity.path}: banned Firebase import "$needle"');
          }
        }
      }
    }

    expect(
      offenders,
      isEmpty,
      reason:
          'Network / Firebase architecture invariant violated. Found:\n${offenders.join('\n')}',
    );
  });
}
