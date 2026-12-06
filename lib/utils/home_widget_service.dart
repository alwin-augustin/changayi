import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import '../models/observation.dart';
import '../theme/layout_tokens.dart';
import 'analytics_service.dart';
import 'ml_date.dart';

class HomeWidgetService {
  static const String _providerName = 'ChangayiWidgetProvider';
  static StreamSubscription<Uri?>? _widgetClickSub;

  static Future<void> update({
    required Observation observation,
  }) async {
    // The widget is Android phone/tablet-only. Skip iOS, web, and Wear OS
    // where launcher AppWidgets are stripped from the manifest.
    if (kIsWeb ||
        defaultTargetPlatform != TargetPlatform.android ||
        AppLayout.isWatchDevice) {
      return;
    }
    try {
      final date = DateTime.tryParse(observation.publishDate) ??
          DateTime.tryParse(observation.id) ??
          DateTime.now();
      final dateStr = formatMlDate(date);

      await HomeWidget.saveWidgetData<String>(
          'observation_title', 'ചങ്ങായി');
      await HomeWidget.saveWidgetData<String>(
          'observation_body', observation.content);
      await HomeWidget.saveWidgetData<String>('observation_date', dateStr);

      await HomeWidget.updateWidget(
        name: _providerName,
        qualifiedAndroidName: 'com.alchamentry.changayi.$_providerName',
      );
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('Failed to update HomeWidget: $e\n$st');
      }
    }
  }

  static Future<void> checkAndTrackWidgetLaunch(
      AnalyticsService analytics) async {
    if (kIsWeb ||
        defaultTargetPlatform != TargetPlatform.android ||
        AppLayout.isWatchDevice) {
      return;
    }
    try {
      final initialUri = await HomeWidget.initiallyLaunchedFromHomeWidget();
      if (initialUri != null) {
        analytics.widgetOpened();
      }
      await _widgetClickSub?.cancel();
      _widgetClickSub = HomeWidget.widgetClicked.listen((uri) {
        if (uri != null) {
          analytics.widgetOpened();
        }
      });
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('Failed to check HomeWidget launch: $e\n$st');
      }
    }
  }

  /// Cancels any active widget-click stream subscription on shutdown/teardown.
  static Future<void> disposeWidgetClickListener() async {
    await _widgetClickSub?.cancel();
    _widgetClickSub = null;
  }
}
