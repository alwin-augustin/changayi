import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

/// Event taxonomy. Custom names stay snake_case; params carry metadata only —
/// never note text, stone text, or anything identifying a user.
class AnalyticsEvents {
  static const observationViewed = 'observation_viewed';
  static const stoneSaved = 'stone_saved';
  static const stoneRemoved = 'stone_removed';
  static const noteAdded = 'note_added';
  static const noteDeleted = 'note_deleted';
  static const shareTapped = 'share_tapped';
  static const shareCompleted = 'share_completed';
  static const themeChanged = 'theme_changed';
  static const notificationPermission = 'notification_permission';
  static const contentSync = 'content_sync';
  static const tabSelected = 'tab_selected';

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

  void observationViewed({required String date, required String category});
  void stoneSaved({required String category});
  void stoneRemoved({required String category});
  void noteAdded({required bool linkedToObservation});
  void noteDeleted();
  void shareTapped({required String category, required String date});

  /// Fired when the share sheet is actually acted on. [method] is `image`
  /// or `copy`; style/format/surface describe the card that left —
  /// [shareTapped] only says the sheet was opened.
  void shareCompleted({
    required String method,
    required String style,
    required String format,
    required String surface,
  });
  void themeChanged({required String theme});
  void notificationPermission({required bool granted});
  void contentSync({required String result, int? entryCount});
  void tabSelected({required String tab});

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
  void observationViewed({required String date, required String category}) =>
      _log(AnalyticsEvents.observationViewed, {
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
  void noteAdded({required bool linkedToObservation}) =>
      _log(AnalyticsEvents.noteAdded, {
        'linked_to_observation': linkedToObservation ? 1 : 0,
      });

  @override
  void noteDeleted() => _log(AnalyticsEvents.noteDeleted, const {});

  @override
  void shareTapped({required String category, required String date}) =>
      _log(AnalyticsEvents.shareTapped, {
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
  void timeIndexOpened({required String screen}) =>
      _log(AnalyticsEvents.timeIndexOpened, {'screen': screen});
}

/// Default for tests and for runs where Firebase failed to initialise.
class NoOpAnalyticsService extends AnalyticsService {
  const NoOpAnalyticsService();

  @override
  void observationViewed({required String date, required String category}) {}
  @override
  void stoneSaved({required String category}) {}
  @override
  void stoneRemoved({required String category}) {}
  @override
  void noteAdded({required bool linkedToObservation}) {}
  @override
  void noteDeleted() {}
  @override
  void shareTapped({required String category, required String date}) {}
  @override
  void shareCompleted({
    required String method,
    required String style,
    required String format,
    required String surface,
  }) {}
  @override
  void themeChanged({required String theme}) {}
  @override
  void notificationPermission({required bool granted}) {}
  @override
  void contentSync({required String result, int? entryCount}) {}
  @override
  void tabSelected({required String tab}) {}
  @override
  void timeIndexOpened({required String screen}) {}
}
