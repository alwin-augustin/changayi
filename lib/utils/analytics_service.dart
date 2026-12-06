import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

/// Event taxonomy. Custom names stay snake_case; params carry metadata only —
/// never note text, stone text, or anything identifying a user.
class AnalyticsEvents {
  static const appOpen = 'app_open';
  static const observationRead = 'observation_read';
  static const stoneSaved = 'stone_saved';
  static const stoneRemoved = 'stone_removed';
  static const noteCreated = 'note_created';
  static const noteDeleted = 'note_deleted';
  static const shareStarted = 'share_started';
  static const shareCompleted = 'share_completed';
  static const widgetOpened = 'widget_opened';
  static const themeChanged = 'theme_changed';
  static const notificationPermission = 'notification_permission';
  static const contentSync = 'content_sync';
  static const tabSelected = 'tab_selected';
  static const notifOpened = 'notif_opened';

  /// The only Time Index event. Month/day/revisit behaviour is never
  /// tracked — private navigation must not become an engagement metric.
  static const timeIndexOpened = 'time_index_opened';
}

/// Single choke point for analytics so the rest of the app never touches the
/// Firebase SDK. Tests inject [NoOpAnalyticsService] (or a recording fake) —
/// the production wiring lives in main.dart and only activates after a
/// successful Firebase init.
abstract class AnalyticsService {
  const AnalyticsService();

  void appOpen();
  void observationRead({required String date, required String category});
  void stoneSaved({required String category});
  void stoneRemoved({required String category});
  void noteCreated({required bool linkedToObservation});
  void noteDeleted();
  void shareStarted({required String category, required String date});

  /// Fired when the share sheet is actually acted on. [method] is `image`
  /// or `copy`; style/format/surface describe the card that left —
  /// [shareStarted] only says the sheet was opened.
  void shareCompleted({
    required String method,
    required String style,
    required String format,
    required String surface,
  });
  void widgetOpened();
  void themeChanged({required String theme});
  void notificationPermission({required bool granted});
  void contentSync({required String result, int? entryCount});
  void tabSelected({required String tab});
  void notifOpened({required String date});

  /// [screen] is `notes` or `stones` — which trail was opened.
  void timeIndexOpened({required String screen});
}

class FirebaseAnalyticsService extends AnalyticsService {
  FirebaseAnalyticsService(this._analytics);

  final FirebaseAnalytics _analytics;

  /// Analytics must never crash the app or surface to the user — a logging
  /// failure is a debugPrint at most.
  void _log(String name, Map<String, Object> params) {
    try {
      _analytics.logEvent(name: name, parameters: params).catchError((e) {
        if (kDebugMode) debugPrint('AnalyticsService: logEvent $name: $e');
        return null;
      });
    } catch (e) {
      if (kDebugMode) debugPrint('AnalyticsService: logEvent $name: $e');
    }
  }

  @override
  void appOpen() => _log(AnalyticsEvents.appOpen, const {});

  @override
  void observationRead({required String date, required String category}) =>
      _log(AnalyticsEvents.observationRead, {
        'date': date,
        'category': category,
      });

  @override
  void stoneSaved({required String category}) =>
      _log(AnalyticsEvents.stoneSaved, {'category': category});

  @override
  void stoneRemoved({required String category}) =>
      _log(AnalyticsEvents.stoneRemoved, {'category': category});

  @override
  void noteCreated({required bool linkedToObservation}) =>
      _log(AnalyticsEvents.noteCreated, {
        'linked_to_observation': linkedToObservation ? 1 : 0,
      });

  @override
  void noteDeleted() => _log(AnalyticsEvents.noteDeleted, const {});

  @override
  void shareStarted({required String category, required String date}) =>
      _log(AnalyticsEvents.shareStarted, {
        'category': category,
        'date': date,
      });

  @override
  void shareCompleted({
    required String method,
    required String style,
    required String format,
    required String surface,
  }) =>
      _log(AnalyticsEvents.shareCompleted, {
        'method': method,
        'style': style,
        'format': format,
        'surface': surface,
      });

  @override
  void widgetOpened() => _log(AnalyticsEvents.widgetOpened, const {});

  @override
  void themeChanged({required String theme}) =>
      _log(AnalyticsEvents.themeChanged, {'theme': theme});

  @override
  void notificationPermission({required bool granted}) =>
      _log(AnalyticsEvents.notificationPermission, {'granted': granted ? 1 : 0});

  @override
  void contentSync({required String result, int? entryCount}) =>
      _log(AnalyticsEvents.contentSync, {
        'result': result,
        'entry_count': ?entryCount,
      });

  @override
  void tabSelected({required String tab}) =>
      _log(AnalyticsEvents.tabSelected, {'tab': tab});

  @override
  void notifOpened({required String date}) =>
      _log(AnalyticsEvents.notifOpened, {'date': date});

  @override
  void timeIndexOpened({required String screen}) =>
      _log(AnalyticsEvents.timeIndexOpened, {'screen': screen});
}

/// Default for tests and for runs where Firebase failed to initialise.
class NoOpAnalyticsService extends AnalyticsService {
  const NoOpAnalyticsService();

  @override
  void appOpen() {}
  @override
  void observationRead({required String date, required String category}) {}
  @override
  void stoneSaved({required String category}) {}
  @override
  void stoneRemoved({required String category}) {}
  @override
  void noteCreated({required bool linkedToObservation}) {}
  @override
  void noteDeleted() {}
  @override
  void shareStarted({required String category, required String date}) {}
  @override
  void shareCompleted({
    required String method,
    required String style,
    required String format,
    required String surface,
  }) {}
  @override
  void widgetOpened() {}
  @override
  void themeChanged({required String theme}) {}
  @override
  void notificationPermission({required bool granted}) {}
  @override
  void contentSync({required String result, int? entryCount}) {}
  @override
  void tabSelected({required String tab}) {}
  @override
  void notifOpened({required String date}) {}
  @override
  void timeIndexOpened({required String screen}) {}
}
