import 'package:changayi/utils/analytics_service.dart';
import 'package:flutter_test/flutter_test.dart';

// Note: Testing FirebaseAnalyticsService fully requires mocking MethodChannels or using firebase_core_testing.
// Here we just verify NoOpAnalyticsService has all methods and doesn't crash, 
// and that AnalyticsEvents constants are as expected.

void main() {
  test('AnalyticsEvents constants are correct', () {
    expect(AnalyticsEvents.observationViewed, 'observation_viewed');
    expect(AnalyticsEvents.stoneSaved, 'stone_saved');
    expect(AnalyticsEvents.stoneRemoved, 'stone_removed');
    expect(AnalyticsEvents.noteAdded, 'note_added');
    expect(AnalyticsEvents.noteDeleted, 'note_deleted');
    expect(AnalyticsEvents.shareTapped, 'share_tapped');
    expect(AnalyticsEvents.themeChanged, 'theme_changed');
    expect(AnalyticsEvents.notificationPermission, 'notification_permission');
    expect(AnalyticsEvents.contentSync, 'content_sync');
    expect(AnalyticsEvents.tabSelected, 'tab_selected');
  });

  test('NoOpAnalyticsService implements all methods without crashing', () {
    const service = NoOpAnalyticsService();

    expect(
        () => service.observationViewed(
            date: '2026-08-01', category: 'Life'),
        returnsNormally);
    expect(() => service.stoneSaved(category: 'Life'), returnsNormally);
    expect(() => service.stoneRemoved(category: 'Life'), returnsNormally);
    expect(() => service.noteAdded(linkedToObservation: true), returnsNormally);
    expect(() => service.noteDeleted(), returnsNormally);
    expect(
        () => service.shareTapped(category: 'Life', date: '2026-08-01'),
        returnsNormally);
    expect(() => service.themeChanged(theme: 'light'), returnsNormally);
    expect(() => service.notificationPermission(granted: true), returnsNormally);
    expect(() => service.contentSync(result: 'changed', entryCount: 5),
        returnsNormally);
    expect(() => service.tabSelected(tab: 'today'), returnsNormally);
  });
}
