import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'package:changayi/components/core/app_hand_icon.dart';
import 'package:changayi/components/navigation/app_tab_bar.dart';
import 'package:changayi/components/patterns/action_bar.dart';
import 'package:changayi/l10n/app_localizations.dart';
import 'package:changayi/models/note.dart';
import 'package:changayi/models/observation.dart';
import 'package:changayi/models/saved_stone.dart';
import 'package:changayi/repositories/app_repository.dart';
import 'package:changayi/screens/kallukal_screen.dart';
import 'package:changayi/screens/notes_screen.dart';
import 'package:changayi/screens/settings_screen.dart';
import 'package:changayi/screens/today_screen.dart';
import 'package:changayi/state/app_state.dart';
import 'package:changayi/state/reading_prefs.dart';
import 'package:changayi/theme/theme_controller.dart';
import 'package:changayi/utils/ml_date.dart';

class _InMemoryRepo implements AppRepository {
  final List<Observation> obs;
  final List<SavedStoneWithObservation> stones;
  final List<Note> notes;

  _InMemoryRepo({
    this.obs = const [],
    List<SavedStoneWithObservation>? stones,
    List<Note>? notes,
  })  : stones = List.of(stones ?? const []),
        notes = List.of(notes ?? const []);

  @override
  Future<List<Observation>> getObservations() async => obs;

  @override
  Future<List<SavedStoneWithObservation>> getSavedStones() async =>
      List.of(stones);

  @override
  Future<void> saveStone(String observationId) async {}

  @override
  Future<void> removeStone(String observationId) async {}

  @override
  Future<void> restoreStone(SavedStone stone) async {}

  @override
  Future<List<Note>> getNotes() async => List.of(notes);

  @override
  Future<void> addNote(Note note) async {
    notes.removeWhere((existing) => existing.id == note.id);
    notes.insert(0, note);
  }

  @override
  Future<void> removeNote(String id) async {
    notes.removeWhere((n) => n.id == id);
  }
}

Widget _wrapApp(Widget child, {double textScale = 1.0}) {
  return MaterialApp(
    locale: const Locale('ml'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    builder: (context, inner) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(textScale),
      ),
      child: inner!,
    ),
    home: Scaffold(body: child),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    PackageInfo.setMockInitialValues(
      appName: 'ചങ്ങായി',
      packageName: 'com.alchamentry.changayi',
      version: '1.4.1',
      buildNumber: '9',
      buildSignature: '',
    );
  });

  testWidgets('AppTabBar renders cleanly without overflow at 1.35x text scale',
      (tester) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _wrapApp(
        Align(
          alignment: Alignment.bottomCenter,
          child: AppTabBar(
            currentIndex: 0,
            onTap: (_) {},
            items: const [
              AppTabBarItem(label: 'ഇന്ന്', icon: AppHandIconData.sprout),
              AppTabBarItem(label: 'കല്ലുകൾ', icon: AppHandIconData.cairn),
              AppTabBarItem(label: 'കുറിപ്പുകൾ', icon: AppHandIconData.book),
              AppTabBarItem(label: 'ഞാൻ', icon: AppHandIconData.person),
            ],
          ),
        ),
        textScale: 1.35,
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('ഇന്ന്'), findsOneWidget);
    expect(find.text('ഞാൻ'), findsOneWidget);
  });

  testWidgets(
      'SettingsScreen reading comfort and reminder controls update ReadingPrefs',
      (tester) async {
    final prefs = ReadingPrefsController();
    addTearDown(prefs.dispose);
    int? changedHour = -1;

    await tester.pumpWidget(
      _wrapApp(
        SettingsScreen(
          themeMode: AppThemeMode.paper,
          onThemeChanged: (_) {},
          readingPrefs: prefs,
          onReminderHourChanged: (hour) async {
            changedHour = hour;
            await prefs.setReminder(enabled: hour != null, hour: hour);
          },
        ),
        textScale: 1.35,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('വലുത്'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('വലുത്'));
    await tester.pumpAndSettle();
    expect(prefs.largeText, isTrue);

    await tester.ensureVisible(find.text('8:00'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('8:00'));
    await tester.pumpAndSettle();
    expect(changedHour, 8);
    expect(prefs.reminderEnabled, isTrue);
    expect(prefs.reminderHour, 8);

    await tester.ensureVisible(find.text('അക്ഷരങ്ങൾ പതുക്കെ തെളിയട്ടെ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('അക്ഷരങ്ങൾ പതുക്കെ തെളിയട്ടെ'));
    await tester.pumpAndSettle();
    expect(prefs.typewriterEnabled, isFalse);
  });

  testWidgets(
      'TodayScreen with typewriter disabled reveals actions and note affordance immediately',
      (tester) async {
    final today = DateTime.now();
    final id = Observation.formatDate(today);
    final controller = AppStateController(
      repository: _InMemoryRepo(
        obs: [
          Observation(
            id: id,
            publishDate: id,
            category: 'notice',
            tags: const [],
            content: 'ജനാലയ്ക്കരികെ വെയിൽ',
            createdAt: today,
            updatedAt: today,
          ),
        ],
      ),
    );
    final prefs = ReadingPrefsController();
    await prefs.setTypewriterEnabled(false);
    await prefs.markFirstStoneHintSeen();
    addTearDown(controller.dispose);
    addTearDown(prefs.dispose);

    await tester.pumpWidget(
      AppStateProvider(
        controller: controller,
        child: _wrapApp(
          TodayScreen(
            onSettings: () {},
            readingPrefs: prefs,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(formatMlDate(today)), findsOneWidget);
    expect(find.text('ജനാലയ്ക്കരികെ വെയിൽ'), findsOneWidget);
    expect(find.text('കുറിപ്പ്'), findsOneWidget);
    expect(
      tester.getCenter(find.byType(ActionBar)).dx,
      moreOrLessEquals(
        tester.getCenter(find.byType(TodayScreen)).dx,
        epsilon: 1.0,
      ),
    );
  });

  testWidgets('Kallukal and Notes screens surface previous-month entries',
      (tester) async {
    final oldDate = DateTime(2025, 11, 10, 9);
    final oldObs = Observation(
      id: '2025-11-10',
      publishDate: '2025-11-10',
      category: 'notice',
      tags: const [],
      content: 'പഴയ കല്ല്',
      createdAt: oldDate,
      updatedAt: oldDate,
    );
    final controller = AppStateController(
      repository: _InMemoryRepo(
        obs: [oldObs],
        stones: [
          SavedStoneWithObservation(
            stone: SavedStone(observationId: '2025-11-10', savedAt: oldDate),
            observation: oldObs,
          ),
        ],
        notes: [
          Note(
            id: 'old-note',
            observationId: '2025-11-10',
            content: 'പഴയ കുറിപ്പ്',
            createdAt: oldDate,
            updatedAt: oldDate,
          ),
        ],
      ),
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      AppStateProvider(
        controller: controller,
        child: _wrapApp(const KallukalScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('പഴയ കല്ല്'), findsOneWidget);

    await tester.pumpWidget(
      AppStateProvider(
        controller: controller,
        child: _wrapApp(const NotesScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('പഴയ കുറിപ്പ്'), findsOneWidget);
    expect(find.text('പഴയ കല്ല്'), findsOneWidget);
  });
}
