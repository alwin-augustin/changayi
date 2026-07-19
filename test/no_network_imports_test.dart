import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Privacy invariant: the App app must not make network requests.
/// The Android release manifest enforces this at the OS level (no INTERNET
/// permission), and PRIVACY.md / STORE_LISTING.md promise it to users.
///
/// This test fails the build if anyone adds a network-capable import under
/// `lib/`, so the structural guarantee can't be broken by accident.
///
/// Allowed surface: notifications (flutter_local_notifications), sharing
/// (share_plus), local storage (shared_preferences), file system (path_provider),
/// timezone math (timezone). None of those reach `package:http` at runtime
/// on Android — `timezone` only imports http from its web entry point, which
/// we never use.
void main() {
  test('release Android manifest declares no INTERNET permission', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml');
    expect(
      manifest.existsSync(),
      isTrue,
      reason: 'Release manifest must exist',
    );
    expect(
      manifest.readAsStringSync(),
      isNot(contains('android.permission.INTERNET')),
      reason: 'The release app must remain unable to make network requests.',
    );
  });

  test('no banned network imports under lib/', () {
    const banned = <String>[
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

    final libDir = Directory('lib');
    expect(libDir.existsSync(), isTrue, reason: 'lib/ must exist');

    final offenders = <String>[];
    for (final entity in libDir.listSync(recursive: true)) {
      if (entity is! File) continue;
      if (!entity.path.endsWith('.dart')) continue;
      final contents = entity.readAsStringSync();
      for (final needle in banned) {
        if (contents.contains(needle)) {
          offenders.add('${entity.path}: contains "$needle"');
        }
      }
    }

    expect(
      offenders,
      isEmpty,
      reason:
          'Privacy invariant violated. App must not make network calls. '
          'Found:\n${offenders.join('\n')}',
    );
  });
}
