import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Payload for one scheduled daily morning observation alert.
class ScheduledDailyReminder {
  final DateTime date;
  final String title;
  final String body;
  final String payload;

  const ScheduledDailyReminder({
    required this.date,
    required this.title,
    required this.body,
    required this.payload,
  });
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  static const int _legacyRecurringId = 1;
  static const int _dailyBaseId = 100;
  static const int maxUpcomingDays = 30;

  static const NotificationDetails _dailyNotificationDetails =
      NotificationDetails(
    android: AndroidNotificationDetails(
      'daily_quote_channel_id',
      'Daily Quotes',
      channelDescription: 'Daily notifications for Changayi app',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  Future<bool>? _permissionRequest;
  void Function(String? payload)? _onTapHandler;
  String? _pendingLaunchPayload;

  bool get isSupportedPlatform =>
      !kIsWeb && (Platform.isIOS || Platform.isAndroid);

  /// Registers a tap callback and immediately replays any cold-start launch
  /// payload captured during [init].
  void setTapHandler(void Function(String? payload)? handler) {
    _onTapHandler = handler;
    final pending = _pendingLaunchPayload;
    if (handler != null && pending != null) {
      _pendingLaunchPayload = null;
      handler(pending);
    }
  }

  Future<void> init() async {
    if (_initialized || !isSupportedPlatform) return;
    tz.initializeTimeZones();
    try {
      final timezone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timezone.identifier));
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to set local timezone location: $e');
    }

    const androidSettings =
        AndroidInitializationSettings('ic_notification');
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
      ),
      onDidReceiveNotificationResponse: _onDidReceive,
    );

    try {
      final details = await _plugin.getNotificationAppLaunchDetails();
      if (details?.didNotificationLaunchApp ?? false) {
        _pendingLaunchPayload = details?.notificationResponse?.payload;
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to inspect notification launch details: $e');
      }
    }
    _initialized = true;
  }

  void _onDidReceive(NotificationResponse response) {
    if (kDebugMode) {
      debugPrint('Notification tapped: ${response.payload}');
    }
    _onTapHandler?.call(response.payload);
  }

  /// Request OS permission. Safe to call multiple times; only fires once.
  Future<bool> requestPermissions() async {
    if (!isSupportedPlatform) return false;
    return _permissionRequest ??= _requestPermissions();
  }

  Future<bool> _requestPermissions() async {
    try {
      if (Platform.isIOS) {
        final granted = await _plugin
            .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(alert: true, badge: true, sound: true);
        return granted ?? false;
      }
      if (Platform.isAndroid) {
        final android = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        final notif = await android?.requestNotificationsPermission() ?? false;
        return notif;
      }
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('Notification permission request failed: $e\n$st');
      }
    }
    return false;
  }

  Future<void> _cancelScheduledDailyIds() async {
    await _plugin.cancel(id: _legacyRecurringId);
    for (int i = 0; i < maxUpcomingDays; i++) {
      await _plugin.cancel(id: _dailyBaseId + i);
    }
  }

  /// Schedules up to [maxUpcomingDays] individual morning notifications, each
  /// carrying that day's own observation line instead of repeating stale copy.
  Future<void> scheduleUpcomingDaily({
    required int hour,
    required List<ScheduledDailyReminder> items,
  }) async {
    if (!isSupportedPlatform || !_initialized) return;
    final safeHour = hour.clamp(0, 23);
    final now = tz.TZDateTime.now(tz.local);

    try {
      await _cancelScheduledDailyIds();
      int slot = 0;
      for (final item in items) {
        if (slot >= maxUpcomingDays) break;
        final scheduled = tz.TZDateTime(
          tz.local,
          item.date.year,
          item.date.month,
          item.date.day,
          safeHour,
        );
        if (!scheduled.isAfter(now)) continue;

        await _plugin.zonedSchedule(
          id: _dailyBaseId + slot,
          title: item.title,
          body: item.body,
          payload: item.payload,
          scheduledDate: scheduled,
          notificationDetails: _dailyNotificationDetails,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
        slot++;
      }
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('Failed to schedule upcoming notifications: $e\n$st');
      }
    }
  }

  /// Schedules a recurring daily fallback reminder at [hour]:00 local time.
  Future<void> scheduleDailyAt({
    required int hour,
    required String title,
    required String body,
    String? payload,
  }) async {
    if (!isSupportedPlatform || !_initialized) return;
    final safeHour = hour.clamp(0, 23);

    try {
      await _cancelScheduledDailyIds();
      await _plugin.zonedSchedule(
        id: _legacyRecurringId,
        title: title,
        body: body,
        payload: payload,
        scheduledDate: _nextInstanceOfHour(safeHour),
        notificationDetails: _dailyNotificationDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('Failed to schedule daily notification: $e\n$st');
      }
    }
  }

  Future<void> cancelDailyReminder() async {
    if (!isSupportedPlatform || !_initialized) return;
    try {
      await _cancelScheduledDailyIds();
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('Failed to cancel daily notification: $e\n$st');
      }
    }
  }

  Future<void> scheduleDaily9AM({
    required String title,
    required String body,
  }) => scheduleDailyAt(hour: 9, title: title, body: body);

  @Deprecated('Use scheduleDailyAt(hour: 7, ...) instead')
  Future<void> scheduleDaily7AM({
    required String title,
    required String body,
  }) => scheduleDailyAt(hour: 7, title: title, body: body);

  tz.TZDateTime _nextInstanceOfHour(int hour) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour);
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}

