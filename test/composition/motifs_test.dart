import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:changayi/composition/home_renderer.dart';
import 'package:changayi/composition/marks.dart';
import 'package:changayi/composition/motifs.dart';
import 'package:changayi/composition/resolved.dart';
import 'package:changayi/composition/resolver.dart';
import 'package:changayi/models/observation.dart';
import 'package:changayi/models/presentation.dart';

PresentationMetadata _meta({
  String family = 'rule',
  String accent = 'rule',
  String? motif,
}) {
  return PresentationMetadata(
    version: 1,
    family: family,
    density: 'medium',
    scale: 'medium',
    alignment: 'left',
    position: 'center',
    lineSpacing: 'normal',
    accent: accent,
    variation: 0,
    motif: motif,
  );
}

Observation _obs({
  required List<String> tags,
  PresentationMetadata? presentation,
}) {
  return Observation(
    id: '2026-11-28',
    publishDate: '2026-11-28',
    content: 'മഴ തോർന്നാലുടനെ\n\nഉറുമ്പുകൾ വീണ്ടും\n\nവരി കെട്ടിത്തുടങ്ങും.',
    category: 'continue',
    tags: tags,
    presentation: presentation,
    createdAt: DateTime(2026, 11, 28),
    updatedAt: DateTime(2026, 11, 28),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('resolveMotifFor', () {
    test('prefers specific physical anchors over broad scene tags', () {
      expect(
        resolveMotifFor(tags: const ['ants', 'rain', 'continuity']),
        ObservationMotif.antsTrail,
      );
      expect(
        resolveMotifFor(tags: const ['rain', 'umbrella', 'morning']),
        ObservationMotif.umbrella,
      );
      expect(
        resolveMotifFor(tags: const ['rain', 'tea', 'window']),
        ObservationMotif.teaCup,
      );
    });

    test('matches Malayalam word-start stems without substring false positives', () {
      expect(
        resolveMotifFor(
          tags: const ['scale', 'weight', 'perspective'],
          content: 'ചെരിപ്പിനുള്ളിൽ കിടക്കുന്നൊരു തരി മണ്ണിനും പാറയോളം ഭാരമാണ്.',
        ),
        ObservationMotif.shoes,
      );
      expect(
        resolveMotifFor(
          tags: const ['waiting', 'queue', 'perspective'],
          content: 'വരിയിൽ മുന്നിൽ നിൽക്കുന്നവരും കാതോർത്തിരുന്നത് കുറച്ചു മുമ്പുവരെയാണ്.',
        ),
        ObservationMotif.cairn,
      );
    });

    test('returns null only when completely untagged without explicit override', () {
      expect(resolveMotifFor(tags: const []), isNull);
      expect(
        resolveMotifFor(tags: const ['patience', 'silence', 'presence']),
        ObservationMotif.cairn,
      );
    });

    test('honors explicit motif override and ignores unknown overrides', () {
      expect(
        resolveMotifFor(
          tags: const [],
          explicitMotif: 'moonStars',
        ),
        ObservationMotif.moonStars,
      );
      expect(
        resolveMotifFor(
          tags: const ['tea'],
          explicitMotif: 'nonexistent',
        ),
        ObservationMotif.teaCup,
      );
    });

    test('resolves a motif for all 365 entries in assets/content.json', () {
      final raw = File('assets/content.json').readAsStringSync();
      final entries = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      expect(entries, hasLength(365));

      for (final entry in entries) {
        final tags = (entry['tags'] as List).cast<String>();
        final content = entry['content'] as String;
        final category = entry['category'] as String;
        final motif = resolveMotifFor(
          tags: tags,
          content: content,
          category: category,
        );
        expect(motif, isNotNull, reason: 'Missing motif for ${entry['date']}');
      }
    });
  });

  group('resolvePresentation with tags', () {
    test('populates resolved.motif when tags resolve a motif', () {
      final resolved = resolvePresentation(
        malayalamText: 'മഴ തോർന്നാലുടനെ ഉറുമ്പുകൾ വീണ്ടും വരി കെട്ടിത്തുടങ്ങും.',
        meta: _meta(accent: 'rule'),
        tags: const ['ants', 'rain'],
        availableWidth: 560,
        availableHeight: 400,
        rendererType: RendererType.home,
      );
      expect(resolved.motif, ObservationMotif.antsTrail);
    });

    test('leaves resolved.motif null when untagged', () {
      final resolved = resolvePresentation(
        malayalamText: 'ചങ്ങായി,\n\nഇന്നും വന്നു.',
        meta: _meta(accent: 'rule'),
        tags: const [],
        availableWidth: 560,
        availableHeight: 400,
        rendererType: RendererType.home,
      );
      expect(resolved.motif, isNull);
    });
  });

  group('ObservationMotifPainter', () {
    test('paints every motif without error at partial and full progress', () {
      for (final motif in ObservationMotif.values) {
        for (final progress in const [0.0, 0.35, 1.0]) {
          final recorder = ui.PictureRecorder();
          final canvas = Canvas(recorder);
          final painter = ObservationMotifPainter(
            motif: motif,
            seed: motif.index,
            color: const Color(0xFF211D17),
            progress: progress,
          );
          painter.paint(canvas, const Size(128, 88));
          final picture = recorder.endRecording();
          picture.dispose();
        }
      }
    });
  });

  group('ObservationMotifWidget & CompositionRenderer', () {
    testWidgets('reveals animated stroke only when revealed flips true',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ObservationMotifWidget(
              motif: ObservationMotif.antsTrail,
              variation: 1,
              color: Colors.black,
              animate: true,
              revealed: false,
            ),
          ),
        ),
      );
      expect(find.byType(CustomPaint), findsWidgets);
      expect(
        tester.widgetList<CustomPaint>(find.byType(CustomPaint)).where(
              (cp) => cp.painter is ObservationMotifPainter,
            ),
        isEmpty,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ObservationMotifWidget(
              motif: ObservationMotif.antsTrail,
              variation: 1,
              color: Colors.black,
              animate: true,
              revealed: true,
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 250));
      expect(
        tester.widgetList<CustomPaint>(find.byType(CustomPaint)).where(
              (cp) => cp.painter is ObservationMotifPainter,
            ),
        hasLength(1),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('snaps immediately under reduceMotion', (tester) async {
      await tester.pumpWidget(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            home: Scaffold(
              body: ObservationMotifWidget(
                motif: ObservationMotif.teaCup,
                variation: 0,
                color: Colors.black,
                animate: true,
                revealed: true,
              ),
            ),
          ),
        ),
      );
      final painters = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((cp) => cp.painter)
          .whereType<ObservationMotifPainter>()
          .toList();
      expect(painters, hasLength(1));
      expect(painters.single.progress, 1.0);
    });

    testWidgets(
        'CompositionRenderer renders motif instead of geometric accent when tagged',
        (tester) async {
      final readingDone = ValueNotifier<bool>(false);
      addTearDown(readingDone.dispose);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  CompositionRenderer(
                    observation: _obs(
                      tags: const ['ants', 'rain', 'continuity'],
                      presentation: _meta(accent: 'rule'),
                    ),
                    seed: '2026-11-28',
                    readingDone: readingDone,
                    onComplete: () => readingDone.value = true,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(ObservationMotifWidget), findsOneWidget);
      expect(find.byType(CompositionAccentWidget), findsNothing);
    });

    testWidgets(
        'CompositionRenderer keeps geometric accent when observation is untagged',
        (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  CompositionRenderer(
                    observation: _obs(
                      tags: const [],
                      presentation: _meta(accent: 'rule'),
                    ),
                    seed: '2026-11-28',
                    onComplete: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(ObservationMotifWidget), findsNothing);
      expect(find.byType(CompositionAccentWidget), findsOneWidget);
    });
  });

  group('Memory bounds & lifecycle regression checks', () {
    test('ObservationMotifPainter cache stays bounded at 256 entries', () {
      ObservationMotifPainter.clearCache();
      for (var seed = 0; seed < 300; seed++) {
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);
        ObservationMotifPainter(
          motif: ObservationMotif.antsTrail,
          seed: seed,
          color: const Color(0xFF211D17),
        ).paint(canvas, const Size(128, 88));
        recorder.endRecording().dispose();
      }
      expect(ObservationMotifPainter.cacheLength, lessThanOrEqualTo(256));
    });

    test('resolvePresentation keeps non-zero tailGap when paragraphSpacing is 0',
        () {
      final resolved = resolvePresentation(
        malayalamText: 'മഴ തോർന്നാലുടനെ ഉറുമ്പുകൾ വീണ്ടും വരി കെട്ടിത്തുടങ്ങും.',
        meta: _meta(family: 'balanced', accent: 'none'),
        tags: const ['ants'],
        availableWidth: 560,
        availableHeight: 400,
        rendererType: RendererType.home,
      );
      expect(resolved.motif, ObservationMotif.antsTrail);
      expect(resolved.tailGap, greaterThanOrEqualTo(14.0));
    });

    test('PresentationMetadata trims blank motif strings to null', () {
      final meta = PresentationMetadata.fromJson(const {'motif': '   '});
      expect(meta.motif, isNull);
    });
  });
}
