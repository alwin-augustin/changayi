import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:changayi/components/navigation/app_navigation_rail.dart';
import 'package:changayi/components/navigation/app_tab_bar.dart';
import 'package:changayi/components/patterns/book_spread.dart';
import 'package:changayi/components/patterns/notification_prime_sheet.dart';
import 'package:changayi/l10n/app_localizations.dart';
import 'package:changayi/main.dart';
import 'package:changayi/models/note.dart';
import 'package:changayi/models/observation.dart';
import 'package:changayi/models/saved_stone.dart';
import 'package:changayi/repositories/app_repository.dart';
import 'package:changayi/share_card/rendering/share_card_view.dart';
import 'package:changayi/state/app_state.dart';
import 'package:changayi/state/reading_prefs.dart';
import 'package:changayi/theme/layout_tokens.dart';
import 'package:changayi/theme/theme_controller.dart';

class _InMemoryTabletRepo implements AppRepository {
  final List<Observation> obs;
  final List<SavedStoneWithObservation> stones;
  final List<Note> notes;

  _InMemoryTabletRepo({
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
  Future<void> removeStone(String observationId) async {
    stones.removeWhere((s) => s.id == observationId);
  }

  @override
  Future<void> restoreStone(SavedStone stone) async {}

  @override
  Future<List<Note>> getNotes() async => List.of(notes);

  @override
  Future<void> addNote(Note note) async {
    notes.removeWhere((n) => n.id == note.id);
    notes.insert(0, note);
  }

  @override
  Future<void> removeNote(String id) async {
    notes.removeWhere((n) => n.id == id);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'ചങ്ങായി',
      packageName: 'com.alchamentry.changayi',
      version: '1.4.2',
      buildNumber: '10',
      buildSignature: '',
    );
  });

  AppStateController buildController() {
    final today = DateTime.now();
    final todayId = Observation.formatDate(today);
    final obsToday = Observation(
      id: todayId,
      publishDate: todayId,
      category: 'notice',
      tags: const [],
      content: 'ചങ്ങായി,\n\nമേശപ്പുറത്തെ വിളക്ക് ഇപ്പോഴും കത്തുന്നു.',
      createdAt: today,
      updatedAt: today,
    );
    final obsOlder = Observation(
      id: '2026-10-05',
      publishDate: '2026-10-05',
      category: 'relief',
      tags: const [],
      content: 'രണ്ടാമത്തെ കല്ല് വായനയ്ക്കായി കാത്തിരിക്കുന്നു.',
      createdAt: DateTime(2026, 10, 5),
      updatedAt: DateTime(2026, 10, 5),
    );
    return AppStateController(
      repository: _InMemoryTabletRepo(
        obs: [obsToday, obsOlder],
        stones: [
          SavedStoneWithObservation(
            stone: SavedStone(observationId: todayId, savedAt: today),
            observation: obsToday,
          ),
          SavedStoneWithObservation(
            stone: SavedStone(
              observationId: '2026-10-05',
              savedAt: DateTime(2026, 10, 5),
            ),
            observation: obsOlder,
          ),
        ],
        notes: [
          Note(
            id: 'note-1',
            observationId: todayId,
            content: 'ആദ്യത്തെ കുറിപ്പ്.',
            createdAt: today,
            updatedAt: today,
          ),
          Note(
            id: 'note-2',
            content: 'രണ്ടാമത്തെ കുറിപ്പ്.',
            createdAt: DateTime(2026, 10, 5),
            updatedAt: DateTime(2026, 10, 5),
          ),
        ],
      ),
    );
  }

  Widget wrapMain({
    required AppStateController controller,
    required ThemeController theme,
    required ReadingPrefsController prefs,
    double textScale = 1.0,
  }) {
    return AppStateProvider(
      controller: controller,
      child: MaterialApp(
        theme: theme.themeData,
        locale: const Locale('ml'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            padding: const EdgeInsets.only(top: 24.0, bottom: 48.0),
          ),
          child: child!,
        ),
        home: MainScreen(
          themeController: theme,
          readingPrefs: prefs,
        ),
      ),
    );
  }

  testWidgets('600x800 Medium tablet uses rail + single-column without spread',
      (tester) async {
    tester.view.physicalSize = const Size(600, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final controller = buildController();
    final theme = ThemeController();
    final prefs = ReadingPrefsController();
    await prefs.setTypewriterEnabled(false);
    await prefs.markFirstStoneHintSeen();
    addTearDown(controller.dispose);
    addTearDown(theme.dispose);
    addTearDown(prefs.dispose);

    await tester.pumpWidget(
      wrapMain(
        controller: controller,
        theme: theme,
        prefs: prefs,
        textScale: 1.35,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AppNavigationRail), findsOneWidget);
    expect(find.byType(AppTabBar), findsNothing);
    expect(tester.takeException(), isNull);

    // Stones stays single-column centered on 600dp (paneWidth = 496dp).
    await tester.tap(find.text('കല്ലുകൾ'));
    await tester.pumpAndSettle();
    expect(find.byType(BookSpread), findsNothing);
    expect(tester.takeException(), isNull);

    // Settings stays single-column on 600dp so segmented controls never clip.
    await tester.tap(find.text('ഞാൻ'));
    await tester.pumpAndSettle();
    expect(find.text('കളിമണ്ണ്'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('1280x800 Expanded tablet opens BookSpread for Stones and Notes',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final controller = buildController();
    final theme = ThemeController();
    final prefs = ReadingPrefsController();
    await prefs.setTypewriterEnabled(false);
    await prefs.markFirstStoneHintSeen();
    addTearDown(controller.dispose);
    addTearDown(theme.dispose);
    addTearDown(prefs.dispose);

    await tester.pumpWidget(
      wrapMain(controller: controller, theme: theme, prefs: prefs),
    );
    await tester.pumpAndSettle();

    // Today desk-margin quick note pad opens next to observation.
    await tester.tap(find.text('കുറിപ്പ്'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('ചങ്ങായി,\n\nമേശപ്പുറത്തെ വിളക്ക് ഇപ്പോഴും കത്തുന്നു.'),
        findsOneWidget);
    await tester.tap(find.text('വേണ്ട'));
    await tester.pumpAndSettle();

    // Kallukal renders BookSpread with newest stone pre-selected on right page.
    await tester.tap(find.text('കല്ലുകൾ'));
    await tester.pumpAndSettle();
    expect(find.byType(BookSpread), findsOneWidget);
    // Selecting second stone updates right page without modal dialog.
    await tester.tap(find.text('രണ്ടാമത്തെ കല്ല് വായനയ്ക്കായി കാത്തിരിക്കുന്നു.'));
    await tester.pumpAndSettle();
    expect(
      find.text('രണ്ടാമത്തെ കല്ല് വായനയ്ക്കായി കാത്തിരിക്കുന്നു.'),
      findsNWidgets(2),
    );

    // Notes renders BookSpread and preserves active draft across rail switch.
    await tester.tap(find.text('കുറിപ്പുകൾ'));
    await tester.pumpAndSettle();
    expect(find.byType(BookSpread), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('കുറിപ്പ്'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'കൂടെ കൊണ്ടുപോയ കുറിപ്പ്');
    await tester.pump();

    // Switch away to Settings and back to Notes — draft remains intact.
    await tester.tap(find.text('ഞാൻ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('കുറിപ്പുകൾ'));
    await tester.pumpAndSettle();
    expect(find.text('കൂടെ കൊണ്ടുപോയ കുറിപ്പ്'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('600x420 split-screen window renders Today and Share without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(600, 420);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final controller = buildController();
    final theme = ThemeController();
    final prefs = ReadingPrefsController();
    await prefs.setTypewriterEnabled(false);
    await prefs.markFirstStoneHintSeen();
    addTearDown(controller.dispose);
    addTearDown(theme.dispose);
    addTearDown(prefs.dispose);

    await tester.pumpWidget(
      wrapMain(
        controller: controller,
        theme: theme,
        prefs: prefs,
        textScale: 1.35,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('പങ്കിടുക'));
    await tester.pumpAndSettle();
    expect(find.byType(ShareCardView), findsAtLeastNWidgets(5));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Notification primer constrains width cleanly on 1280x800 tablet',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ml'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Builder(
          builder: (context) {
            ctx = context;
            return const Scaffold(body: SizedBox.shrink());
          },
        ),
      ),
    );

    // ignore: unawaited_futures
    showNotificationPrimeSheet(ctx);
    await tester.pumpAndSettle();

    final box = tester.renderObject<RenderBox>(
      find.ancestor(
        of: find.text('നാളെയും കാണാം?'),
        matching: find.byType(Container),
      ).first,
    );
    expect(box.size.width, lessThanOrEqualTo(480.0));
    expect(AppLayout.isExpandedWindow(ctx), isTrue);
    expect(tester.takeException(), isNull);
  });

  Future<void> expectMeetsA11yGuidelines(WidgetTester tester) async {
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  }

  testWidgets(
      '1280x800 Expanded tablet passes accessibility guidelines at 1.8x scale',
      (tester) async {
    final handle = tester.ensureSemantics();
    addTearDown(handle.dispose);

    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final controller = buildController();
    final theme = ThemeController();
    final prefs = ReadingPrefsController();
    await prefs.setTypewriterEnabled(false);
    await prefs.markFirstStoneHintSeen();
    addTearDown(controller.dispose);
    addTearDown(theme.dispose);
    addTearDown(prefs.dispose);

    await tester.pumpWidget(
      wrapMain(
        controller: controller,
        theme: theme,
        prefs: prefs,
        textScale: 1.8,
      ),
    );
    await tester.pumpAndSettle();
    await expectMeetsA11yGuidelines(tester);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('കല്ലുകൾ'));
    await tester.pumpAndSettle();
    await expectMeetsA11yGuidelines(tester);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('കുറിപ്പുകൾ'));
    await tester.pumpAndSettle();
    await expectMeetsA11yGuidelines(tester);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('ഞാൻ'));
    await tester.pumpAndSettle();
    await expectMeetsA11yGuidelines(tester);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('ഇന്ന്'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('പങ്കിടുക'));
    await tester.pumpAndSettle();
    await expectMeetsA11yGuidelines(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      '600x800 Medium tablet & NotificationPrimer pass accessibility guidelines at 1.8x scale',
      (tester) async {
    final handle = tester.ensureSemantics();
    addTearDown(handle.dispose);

    tester.view.physicalSize = const Size(600, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final controller = buildController();
    final theme = ThemeController();
    final prefs = ReadingPrefsController();
    await prefs.setTypewriterEnabled(false);
    await prefs.markFirstStoneHintSeen();
    addTearDown(controller.dispose);
    addTearDown(theme.dispose);
    addTearDown(prefs.dispose);

    await tester.pumpWidget(
      wrapMain(
        controller: controller,
        theme: theme,
        prefs: prefs,
        textScale: 1.8,
      ),
    );
    await tester.pumpAndSettle();
    await expectMeetsA11yGuidelines(tester);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('ഞാൻ'));
    await tester.pumpAndSettle();
    await expectMeetsA11yGuidelines(tester);
    expect(tester.takeException(), isNull);

    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        theme: theme.themeData,
        locale: const Locale('ml'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.8),
          ),
          child: child!,
        ),
        home: Builder(
          builder: (context) {
            ctx = context;
            return const Scaffold(body: SizedBox.shrink());
          },
        ),
      ),
    );

    // ignore: unawaited_futures
    showNotificationPrimeSheet(ctx);
    await tester.pumpAndSettle();
    await expectMeetsA11yGuidelines(tester);
    expect(tester.takeException(), isNull);
  });
}
