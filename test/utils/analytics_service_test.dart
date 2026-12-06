import 'package:changayi/utils/analytics_service.dart';
import 'package:flutter_test/flutter_test.dart';

// Note: Testing FirebaseAnalyticsService fully requires mocking MethodChannels or using firebase_core_testing.
// Here we just verify NoOpAnalyticsService has all methods and doesn't crash, 
// and that AnalyticsEvents constants are as expected.

void main() {
  test('AnalyticsEvents constants are correct', () {
    expect(AnalyticsEvents.appOpen, 'app_open');
    expect(AnalyticsEvents.observationRead, 'observation_read');
    expect(AnalyticsEvents.stoneSaved, 'stone_saved');
    expect(AnalyticsEvents.stoneRemoved, 'stone_removed');
    expect(AnalyticsEvents.noteCreated, 'note_created');
    expect(AnalyticsEvents.noteDeleted, 'note_deleted');
    expect(AnalyticsEvents.shareStarted, 'share_started');
    expect(AnalyticsEvents.shareCompleted, 'share_completed');
    expect(AnalyticsEvents.widgetOpened, 'widget_opened');
    expect(AnalyticsEvents.themeChanged, 'theme_changed');
    expect(AnalyticsEvents.notificationPermission, 'notification_permission');
    expect(AnalyticsEvents.contentSync, 'content_sync');
    expect(AnalyticsEvents.tabSelected, 'tab_selected');
    expect(AnalyticsEvents.notifOpened, 'notif_opened');
    expect(AnalyticsEvents.timeIndexOpened, 'time_index_opened');
  });

  test('NoOpAnalyticsService implements all methods without crashing', () {
    const service = NoOpAnalyticsService();

    expect(() => service.appOpen(), returnsNormally);
    expect(
        () => service.observationRead(
            date: '2026-08-01', category: 'Life'),
        returnsNormally);
    expect(() => service.stoneSaved(category: 'Life'), returnsNormally);
    expect(() => service.stoneRemoved(category: 'Life'), returnsNormally);
    expect(() => service.noteCreated(linkedToObservation: true), returnsNormally);
    expect(() => service.noteDeleted(), returnsNormally);
    expect(
        () => service.shareStarted(category: 'Life', date: '2026-08-01'),
        returnsNormally);
    expect(
        () => service.shareCompleted(
              method: 'image',
              style: 'classic',
              format: '4x5',
              surface: 'light',
            ),
        returnsNormally);
    expect(() => service.widgetOpened(), returnsNormally);
    expect(() => service.themeChanged(theme: 'light'), returnsNormally);
    expect(() => service.notificationPermission(granted: true), returnsNormally);
    expect(() => service.contentSync(result: 'changed', entryCount: 5),
        returnsNormally);
    expect(() => service.tabSelected(tab: 'today'), returnsNormally);
    expect(() => service.notifOpened(date: '2026-08-01'), returnsNormally);
    expect(() => service.timeIndexOpened(screen: 'stones'), returnsNormally);
  });
}
