import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:changayi/components/motion/reveal.dart';
import 'package:changayi/components/navigation/app_navigation_rail.dart';
import 'package:changayi/components/navigation/app_tab_bar.dart';
import 'package:changayi/components/patterns/action_bar.dart';
import 'package:changayi/components/patterns/handwritten_text.dart';
import 'package:changayi/composition/motifs.dart';
import 'package:changayi/l10n/app_localizations.dart';
import 'package:changayi/main.dart';
import 'package:changayi/models/note.dart';
import 'package:changayi/models/observation.dart';
import 'package:changayi/models/saved_stone.dart';
import 'package:changayi/repositories/app_repository.dart';
import 'package:changayi/screens/today_screen.dart';
import 'package:changayi/state/app_state.dart';
import 'package:changayi/theme/theme_controller.dart';
import 'package:changayi/utils/home_widget_service.dart';

class _FakeRepository implements AppRepository {
  final List<Observation> _obs;
  final List<SavedStoneWithObservation> _stones = [];
  final List<Note> _notes = [];
  _FakeRepository(this._obs);

  Observation? _findObs(String id) {
    for (final o in _obs) {
      if (o.id == id) return o;
    }
    return null;
  }

  @override
  Future<List<Observation>> getObservations() async => _obs;

  @override
  Future<List<SavedStoneWithObservation>> getSavedStones() async =>
      List.of(_stones);

  @override
  Future<void> saveStone(String observationId) async {
    final obs = _findObs(observationId);
    if (obs == null) return;
    _stones.removeWhere((s) => s.stone.observationId == observationId);
    _stones.insert(
      0,
      SavedStoneWithObservation(
        stone: SavedStone(
          observationId: observationId,
          savedAt: DateTime.now(),
        ),
        observation: obs,
      ),
    );
  }

  @override
  Future<void> removeStone(String observationId) async {
    _stones.removeWhere((s) => s.stone.observationId == observationId);
  }

  @override
  Future<void> restoreStone(SavedStone stone) async {
    final obs = _findObs(stone.observationId);
    if (obs == null) return;
    if (_stones.any((s) => s.stone.observationId == stone.observationId)) {
      return;
    }
    _stones.insert(
      0,
      SavedStoneWithObservation(stone: stone, observation: obs),
    );
  }

  @override
  Future<List<Note>> getNotes() async => List.of(_notes);

  @override
  Future<void> addNote(Note note) async {
    _notes.insert(0, note);
  }

  @override
  Future<void> removeNote(String id) async {
    _notes.removeWhere((n) => n.id == id);
  }
}

Widget _wrap(Widget child) {
  return MaterialApp(
    locale: const Locale('ml'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: child,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  testWidgets('MainScreen renders bottom tab bar on mobile screens',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller =
        AppStateController(repository: _FakeRepository(const []));
    final theme = ThemeController();

    await tester.pumpWidget(
      AppStateProvider(
        controller: controller,
        child: _wrap(MainScreen(themeController: theme)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppTabBar), findsOneWidget);
    expect(find.byType(AppNavigationRail), findsNothing);
    expect(find.text('ഇന്ന്'), findsWidgets);
    expect(find.text('കല്ലുകൾ'), findsWidgets);
    expect(find.text('കുറിപ്പുകൾ'), findsWidgets);
    expect(find.text('ഞാൻ'), findsWidgets);

    controller.dispose();
    theme.dispose();
  });

  testWidgets('MainScreen renders navigation rail on tablet screens',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller =
        AppStateController(repository: _FakeRepository(const []));
    final theme = ThemeController();

    await tester.pumpWidget(
      AppStateProvider(
        controller: controller,
        child: _wrap(MainScreen(themeController: theme)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppNavigationRail), findsOneWidget);
    expect(find.byType(AppTabBar), findsNothing);
    expect(find.text('ഇന്ന്'), findsWidgets);
    expect(find.text('കല്ലുകൾ'), findsWidgets);
    expect(find.text('കുറിപ്പുകൾ'), findsWidgets);
    expect(find.text('ഞാൻ'), findsWidgets);

    controller.dispose();
    theme.dispose();
  });

  group('AppStateController', () {
    test('toggleSave stores ISO date as id and date', () async {
      final today = DateTime.now();
      final todayStr =
          "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";
      final now = DateTime.now();
      final controller = AppStateController(
        repository: _FakeRepository([
          Observation(
            id: todayStr,
            publishDate: todayStr,
            category: 'x',
            tags: const [],
            content: 'a',
            createdAt: now,
            updatedAt: now,
          ),
        ]),
      );
      await Future<void>.delayed(Duration.zero);

      await controller.toggleSave();
      expect(controller.savedStones.single.id, todayStr);
      expect(controller.isCurrentSaved, isTrue);

      await controller.toggleSave();
      expect(controller.savedStones, isEmpty);
      expect(controller.isCurrentSaved, isFalse);
      controller.dispose();
    });

    testWidgets('AppStateProvider.read accesses controller without subscribing to rebuilds',
        (tester) async {
      final repo = _FakeRepository([
        Observation(
          id: '2026-06-15',
          publishDate: '2026-06-15',
          content: 'ആദ്യത്തെ നിരീക്ഷണം',
          category: 'notice',
          tags: const [],
          createdAt: DateTime.utc(2026, 6, 15),
          updatedAt: DateTime.utc(2026, 6, 15),
        ),
      ]);
      final controller = AppStateController(
        repository: repo,
        clock: () => DateTime.utc(2026, 6, 15, 10, 0, 0),
      );

      int readBuildCount = 0;
      int ofBuildCount = 0;

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: AppStateProvider(
            controller: controller,
            child: Column(
              children: [
                Builder(builder: (context) {
                  readBuildCount++;
                  AppStateProvider.read(context);
                  return const Text('read');
                }),
                Builder(builder: (context) {
                  ofBuildCount++;
                  AppStateProvider.of(context);
                  return const Text('of');
                }),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final initialRead = readBuildCount;
      final initialOf = ofBuildCount;

      // Trigger a state change
      await controller.toggleSave();
      await tester.pumpAndSettle();

      // read widget was not subscribed to rebuilds, of widget was subscribed and rebuilt
      expect(readBuildCount, initialRead);
      expect(ofBuildCount, initialOf + 1);
      controller.dispose();
    });
  });

  group('HandwrittenText', () {
    testWidgets('same seed renders identical style + rotation', (tester) async {
      const text = 'അളിയാ, ജനാല കാണുന്നു';
      const seed = '2026-06-15';

      Future<({TextStyle style, double angle})> render() async {
        await tester.pumpWidget(
          _wrap(const HandwrittenText(text: text, seed: seed)),
        );
        await tester.pumpAndSettle();
        final renderedText = tester.widget<Text>(find.text(text));
        final rotate = tester.widget<Transform>(
          find.ancestor(
            of: find.text(text),
            matching: find.byType(Transform),
          ),
        );
        final m = rotate.transform.storage;
        final angle = math.atan2(m[1], m[0]);
        return (style: renderedText.style!, angle: angle);
      }

      final a = await render();
      final b = await render();
      expect(a.style.height, equals(b.style.height));
      expect(a.style.letterSpacing, equals(b.style.letterSpacing));
      expect(a.style.color, equals(b.style.color));
      expect(a.angle, equals(b.angle));
    });

    testWidgets('rotation, line-height, letter-spacing within brand bounds',
        (tester) async {
      // Sweep many seeds; assert every result stays inside the documented caps.
      for (var i = 0; i < 50; i++) {
        await tester.pumpWidget(
          _wrap(HandwrittenText(text: 'x', seed: 'seed-$i')),
        );
        await tester.pumpAndSettle();
        final renderedText = tester.widget<Text>(find.text('x'));
        final rotate = tester.widget<Transform>(
          find.ancestor(
            of: find.text('x'),
            matching: find.byType(Transform),
          ),
        );
        final m = rotate.transform.storage;
        final angle = math.atan2(m[1], m[0]);

        // height is base 1.52, plus the date-seeded "today's hand" drift
        // (±0.03, AppTypography._heightDrift) and the per-seed drift (±0.03)
        expect(renderedText.style!.height,
            inInclusiveRange(1.52 - 0.06 - 1e-9, 1.52 + 0.06 + 1e-9));
        // letter-spacing is 0, plus date drift (±0.25) and per-seed (±0.3)
        expect(renderedText.style!.letterSpacing,
            inInclusiveRange(-0.55 - 1e-9, 0.55 + 1e-9));
        // rotation is 0 ± 0.4°
        const maxRad = 0.4 * math.pi / 180.0;
        expect(angle, inInclusiveRange(-maxRad - 1e-9, maxRad + 1e-9));
      }
    });
  });

  group('Lifecycle & leak regressions', () {
    testWidgets(
      'TodayScreen keeps revealed state on save toggle and resets on day rollover',
      (tester) async {
        var day = DateTime(2026, 6, 15, 12);
        final obsDay1 = Observation(
          id: '2026-06-15',
          publishDate: '2026-06-15',
          content: 'ഒരു ചെറിയ വരി',
          category: 'notice',
          tags: const ['rain'],
          createdAt: DateTime(2026, 6, 15),
          updatedAt: DateTime(2026, 6, 15),
        );
        final obsDay2 = Observation(
          id: '2026-06-16',
          publishDate: '2026-06-16',
          content: 'അടുത്ത ദിവസത്തെ വരി',
          category: 'notice',
          tags: const ['lamp'],
          createdAt: DateTime(2026, 6, 16),
          updatedAt: DateTime(2026, 6, 16),
        );

        final controller = AppStateController(
          repository: _FakeRepository([obsDay1, obsDay2]),
          clock: () => day,
        );
        final theme = ThemeController();
        addTearDown(controller.dispose);
        addTearDown(theme.dispose);

        await tester.pumpWidget(
          _wrap(
            Theme(
              data: theme.themeData,
              child: AppStateProvider(
                controller: controller,
                child: Scaffold(
                  body: TodayScreen(onSettings: () {}),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('ഒരു ചെറിയ വരി'), findsOneWidget);
        Finder actionOpacityFinder() => find.ancestor(
              of: find.byType(ActionBar),
              matching: find.byType(AnimatedOpacity),
            );
        expect(
          tester.widget<AnimatedOpacity>(actionOpacityFinder()).opacity,
          1.0,
        );
        expect(
          tester
              .widget<ObservationMotifWidget>(
                find.byType(ObservationMotifWidget),
              )
              .revealed,
          isTrue,
        );

        // Bookmarking toggles save state without resetting reading completion.
        await controller.toggleSave();
        await tester.pump();
        expect(
          tester.widget<AnimatedOpacity>(actionOpacityFinder()).opacity,
          1.0,
        );

        // Rolling over to the next day constructs a fresh observation view
        // whose ActionBar and motif start hidden until reading completes.
        day = DateTime(2026, 6, 16, 12);
        expect(controller.refreshForCurrentDay(), isTrue);
        await tester.pump();

        expect(find.text('അടുത്ത ദിവസത്തെ വരി'), findsOneWidget);
        expect(
          tester.widget<AnimatedOpacity>(actionOpacityFinder()).opacity,
          0.0,
        );
        expect(
          tester
              .widget<ObservationMotifWidget>(
                find.byType(ObservationMotifWidget),
              )
              .revealed,
          isFalse,
        );

        await tester.pumpAndSettle();
        expect(
          tester.widget<AnimatedOpacity>(actionOpacityFinder()).opacity,
          1.0,
        );
        expect(
          tester
              .widget<ObservationMotifWidget>(
                find.byType(ObservationMotifWidget),
              )
              .revealed,
          isTrue,
        );
      },
    );

    testWidgets('Reveal cancels pending delay timer cleanly when unmounted',
        (tester) async {
      final theme = ThemeController();
      addTearDown(theme.dispose);

      await tester.pumpWidget(
        _wrap(
          Theme(
            data: theme.themeData,
            child: const Reveal(
              delay: Duration(seconds: 5),
              child: Text('delayed'),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pumpWidget(_wrap(const SizedBox.shrink()));
      await tester.pump();
    });

    test('HomeWidgetService.disposeWidgetClickListener completes cleanly',
        () async {
      await HomeWidgetService.disposeWidgetClickListener();
    });
  });
}
