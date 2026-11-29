import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  Future<bool>? _permissionRequest;

  bool get isSupportedPlatform =>
      !kIsWeb && (Platform.isIOS || Platform.isAndroid);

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
    _initialized = true;
  }

  void _onDidReceive(NotificationResponse response) {
    if (kDebugMode) {
      debugPrint('Notification tapped: ${response.payload}');
    }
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

  /// Schedules the daily reminder at [hour]:00 local time (clamped 0..23).
  Future<void> scheduleDailyAt({
    required int hour,
    required String title,
    required String body,
  }) async {
    if (!isSupportedPlatform || !_initialized) return;
    const notificationId = 1;
    final safeHour = hour.clamp(0, 23);

    try {
      await _plugin.zonedSchedule(
        id: notificationId,
        title: title,
        body: body,
        scheduledDate: _nextInstanceOfHour(safeHour),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'daily_quote_channel_id',
            'Daily Quotes',
            channelDescription: 'Daily notifications for Changayi app',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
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
      await _plugin.cancel(id: 1);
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

