import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:changayi/l10n/app_localizations.dart';
import 'package:changayi/main.dart';
import 'package:changayi/models/note.dart';
import 'package:changayi/models/observation.dart';
import 'package:changayi/models/saved_stone.dart';
import 'package:changayi/repositories/app_repository.dart';
import 'package:changayi/state/app_state.dart';
import 'package:changayi/state/reading_prefs.dart';
import 'package:changayi/theme/layout_tokens.dart';
import 'package:changayi/theme/theme_controller.dart';
import 'package:changayi/wrist/wrist_shell.dart';

class _InMemoryWearRepo implements AppRepository {
  final List<Observation> obs;
  final List<SavedStoneWithObservation> stones;

  _InMemoryWearRepo({
    required this.obs,
    List<SavedStoneWithObservation>? stones,
  }) : stones = List.of(stones ?? const []);

  @override
  Future<List<Observation>> getObservations() async => obs;

  @override
  Future<List<SavedStoneWithObservation>> getSavedStones() async =>
      List.of(stones);

  @override
  Future<void> saveStone(String observationId) async {
    if (stones.any((s) => s.id == observationId)) return;
    final found = obs.firstWhere((o) => o.id == observationId);
    stones.insert(
      0,
      SavedStoneWithObservation(
        stone: SavedStone(
          observationId: observationId,
          savedAt: DateTime.now(),
        ),
        observation: found,
      ),
    );
  }

  @override
  Future<void> removeStone(String observationId) async {
    stones.removeWhere((s) => s.id == observationId);
  }

  @override
  Future<void> restoreStone(SavedStone stone) async {}

  @override
  Future<List<Note>> getNotes() async => const [];

  @override
  Future<void> addNote(Note note) async {}

  @override
  Future<void> removeNote(String id) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'ചങ്ങായി',
      packageName: 'com.alchamentry.changayi',
      version: '1.5.0',
      buildNumber: '11',
      buildSignature: '',
    );
  });

  test('splitWristStanzas strips greeting line and splits stanzas', () {
    expect(
      splitWristStanzas(
        'ചങ്ങായി,\n\nആദ്യത്തെ വരി ഇതാണ്.\n\nരണ്ടാമത്തെ വരി ഇവിടെ.',
      ),
      ['ആദ്യത്തെ വരി ഇതാണ്.', 'രണ്ടാമത്തെ വരി ഇവിടെ.'],
    );
  });

  Widget wrapWear({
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

  testWidgets('192x192 small watch renders at 1.3x textScale without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(192, 192);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final today = DateTime.now();
    final todayId = Observation.formatDate(today);
    final controller = AppStateController(
      repository: _InMemoryWearRepo(
        obs: [
          Observation(
            id: todayId,
            publishDate: todayId,
            category: 'relief',
            tags: const [],
            content:
                'ചങ്ങായി,\n\nഉയർത്തിപ്പിടിച്ചിരുന്നതെന്ന് തോന്നുന്ന ഒരു ചെറിയ നിരീക്ഷണം.',
            createdAt: today,
            updatedAt: today,
          ),
        ],
      ),
    );
    final theme = ThemeController();
    final prefs = ReadingPrefsController();
    addTearDown(controller.dispose);
    addTearDown(theme.dispose);
    addTearDown(prefs.dispose);

    await tester.pumpWidget(
      wrapWear(
        controller: controller,
        theme: theme,
        prefs: prefs,
        textScale: 1.3,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(WristShell), findsOneWidget);
    expect(tester.takeException(), isNull);
    final ctx = tester.element(find.byType(WristShell));
    expect(AppLayout.isWatch(ctx), isTrue);
    expect(
      find.textContaining(RegExp(r'^\d{2}:\d{2}$')),
      findsOneWidget,
    );
  });

  testWidgets('Rotary encoder messages page stanzas and scroll watch lists',
      (tester) async {
    tester.view.physicalSize = const Size(454, 454);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    final today = DateTime.now();
    final todayId = Observation.formatDate(today);
    final controller = AppStateController(
      repository: _InMemoryWearRepo(
        obs: [
          Observation(
            id: todayId,
            publishDate: todayId,
            category: 'notice',
            tags: const [],
            content:
                'ചങ്ങായി,\n\nആദ്യത്തെ വരി.\n\nരണ്ടാമത്തെ വരി.',
            createdAt: today,
            updatedAt: today,
          ),
        ],
      ),
    );
    final theme = ThemeController();
    final prefs = ReadingPrefsController();
    addTearDown(controller.dispose);
    addTearDown(theme.dispose);
    addTearDown(prefs.dispose);

    await tester.pumpWidget(
      wrapWear(controller: controller, theme: theme, prefs: prefs),
    );
    await tester.pumpAndSettle();

    expect(find.text('ആദ്യത്തെ വരി.'), findsOneWidget);

    const codec = StandardMethodCodec();
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      'com.alchamentry.changayi/device',
      codec.encodeMethodCall(const MethodCall('rotaryScroll', 64.0)),
      (_) {},
    );
    await tester.pumpAndSettle();

    expect(find.text('രണ്ടാമത്തെ വരി.'), findsOneWidget);
    expect(find.text('സൂക്ഷിക്കൂ'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
