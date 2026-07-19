import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:changayi/components/patterns/handwritten_text.dart';
import 'package:changayi/l10n/app_localizations.dart';
import 'package:changayi/main.dart';
import 'package:changayi/models/note.dart';
import 'package:changayi/models/observation.dart';
import 'package:changayi/models/saved_stone.dart';
import 'package:changayi/repositories/app_repository.dart';
import 'package:changayi/state/app_state.dart';
import 'package:changayi/theme/theme_controller.dart';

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

  testWidgets('MainScreen renders tab bar with localized labels',
      (tester) async {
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
}
