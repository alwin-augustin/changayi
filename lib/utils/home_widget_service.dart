import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import '../models/observation.dart';
import 'ml_date.dart';

class HomeWidgetService {
  static const String _providerName = 'ChangayiWidgetProvider';

  static Future<void> update({
    required Observation observation,
  }) async {
    try {
      final date = DateTime.tryParse(observation.publishDate) ??
          DateTime.tryParse(observation.id) ??
          DateTime.now();
      final dateStr = formatMlDate(date);

      await HomeWidget.saveWidgetData<String>(
          'observation_title', 'ഇന്നത്തെ ചിന്ത');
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
}
