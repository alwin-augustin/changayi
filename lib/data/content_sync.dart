import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/presentation.dart';
import 'database.dart';

enum SyncStatus { changed, notModified, failed }

class SyncResult {
  final SyncStatus status;

  /// Number of entries upserted; set only when [status] is changed.
  final int? entryCount;

  const SyncResult(this.status, {this.entryCount});
}

/// Fetches the hosted content.json and upserts it into SQLite.
///
/// This is the ONLY file in the app allowed to touch the network directly
/// (enforced by test/network_allowlist_test.dart). Every failure path keeps
/// serving whatever is already in SQLite and swallows the error — sync is
/// best-effort, never user-visible.
class ContentSyncService {
  // The feed URL is injected as [contentUrl] — see _kContentUrl in
  // lib/main.dart — so tests can point this at a local fake.
  static const _etagKey = 'content_etag';
  static const _lastAttemptKey = 'last_sync_attempt_at';
  static const _timeout = Duration(seconds: 10);
  static final _datePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  final AppDatabase _db;
  final http.Client _client;
  final String contentUrl;
  final Duration minInterval;
  final DateTime Function() _clock;

  ContentSyncService({
    required AppDatabase db,
    required http.Client client,
    required this.contentUrl,
    this.minInterval = const Duration(hours: 6),
    DateTime Function()? clock,
  })  : _db = db,
        _client = client,
        _clock = clock ?? DateTime.now;

  /// Releases the HTTP client's sockets. The service is unusable afterwards.
  void close() => _client.close();

  /// One sync attempt. Returns null when throttled (last attempt was less
  /// than [minInterval] ago and [force] is false) so callers can tell
  /// "didn't run" apart from a real not-modified response.
  Future<SyncResult?> sync({bool force = false}) async {
    final prefs = _db.preferencesDao;

    if (!force) {
      final lastRaw = await prefs.get(_lastAttemptKey);
      final last = lastRaw == null ? null : DateTime.tryParse(lastRaw);
      if (last != null && _clock().difference(last) < minInterval) {
        return null;
      }
    }

    // Record the attempt regardless of outcome: a failing server must not
    // turn every resume into a request storm.
    await prefs.set(_lastAttemptKey, _clock().toUtc().toIso8601String());

    final etag = await prefs.get(_etagKey);

    final http.Response response;
    try {
      response = await _client
          .get(
            Uri.parse(contentUrl),
            headers: {'If-None-Match': ?etag},
          )
          .timeout(_timeout);
    } catch (e) {
      if (kDebugMode) debugPrint('ContentSyncService: fetch failed: $e');
      return const SyncResult(SyncStatus.failed);
    }

    if (response.statusCode == 304) {
      return const SyncResult(SyncStatus.notModified);
    }
    if (response.statusCode != 200) {
      if (kDebugMode) {
        debugPrint('ContentSyncService: HTTP ${response.statusCode}');
      }
      return const SyncResult(SyncStatus.failed);
    }

    final rows = _parse(response.body);
    if (rows == null) {
      if (kDebugMode) debugPrint('ContentSyncService: malformed content');
      return const SyncResult(SyncStatus.failed);
    }

    await _db.observationDao.upsertAll(rows);

    final newEtag = response.headers['etag'];
    if (newEtag != null) await prefs.set(_etagKey, newEtag);

    return SyncResult(SyncStatus.changed, entryCount: rows.length);
  }

  /// Validate and map the remote JSON to companions. Same array schema as
  /// the bundled asset so app, site and host share one shape. Any entry that
  /// fails validation fails the whole batch — a partial import would leave
  /// the DB silently behind the server.
  List<ObservationsCompanion>? _parse(String body) {
    final Object? decoded;
    try {
      decoded = jsonDecode(body);
    } catch (_) {
      return null;
    }
    if (decoded is! List) return null;

    final now = _clock().toUtc().toIso8601String();
    final rows = <ObservationsCompanion>[];
    for (final entry in decoded) {
      if (entry is! Map<String, dynamic>) return null;
      final date = entry['date'];
      final content = entry['content'];
      final category = entry['category'];
      if (date is! String || content is! String || category is! String) {
        return null;
      }
      if (date.isEmpty || content.isEmpty || category.isEmpty) return null;
      if (!_datePattern.hasMatch(date)) return null;

      final tagList = entry['tags'];
      final tags =
          tagList is List ? tagList.whereType<String>().join(',') : null;

      final presentationJson =
          tryEncodePresentationJson(entry['presentation'] as Map<String, dynamic>?);

      rows.add(
        ObservationsCompanion.insert(
          id: date,
          publishDate: date,
          content: content,
          category: category,
          tags: Value(tags),
          createdAt: date,
          updatedAt: now,
          presentation: Value(presentationJson),
        ),
      );
    }
    return rows;
  }
}
