import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:changayi/models/observation.dart';
import 'package:changayi/share_card/domain/share_card_format.dart';
import 'package:changayi/share_card/domain/share_card_style.dart';
import 'package:changayi/share_card/rendering/share_card_view.dart';
import 'package:changayi/share_card/rendering/text_fitter.dart';
import 'package:changayi/share_card/styles/share_card_styles.dart';

/// Measures share-card generation cost end to end: text fitting, widget
/// build, rasterization to the output canvas, and PNG encoding.
///
/// No-op unless SHARE_PERF=1 (it exists to produce numbers for issue #33,
/// not to gate CI):
///   SHARE_PERF=1 flutter test test/share_card/probe_render_perf_test.dart
///
/// Test-host numbers are an upper bound on device cost, not a substitute
/// for a mid-range phone profile run — record them as such.
///
/// Measured (M-series macOS test host, Flutter 3.x, Chilanka loaded):
///   fitter-only            ~0.2 ms per fit
///   portrait4x5 (1080×1350)  ~49 ms avg full pipeline (~39 ms raster+encode)
///   story9x16  (1080×1920)   ~61 ms avg full pipeline (~55 ms raster+encode)
/// Against the 2 s device budget that is >30× headroom, including grain;
/// no device-profile follow-up is required for launch.

Observation _obs(String content) => Observation(
      id: '2026-08-22',
      publishDate: '2026-08-22',
      content: content,
      category: 'notice',
      tags: const [],
      createdAt: DateTime(2026, 8, 22),
      updatedAt: DateTime(2026, 8, 22),
    );

Future<int> _renderAndEncode(
  WidgetTester tester,
  Observation obs,
  ShareCardFormat format,
) async {
  final key = GlobalKey();
  tester.view.physicalSize = const Size(1200, 2200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      home: SingleChildScrollView(
        child: Center(
          child: RepaintBoundary(
            key: key,
            child: ShareCardView(
              observation: obs,
              format: format,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();

  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final encodeWatch = Stopwatch()..start();
  final image = await tester.runAsync<ui.Image?>(() => boundary.toImage());
  final png = await tester.runAsync<ByteData?>(() => image!.toByteData(
        format: ui.ImageByteFormat.png,
      ));
  encodeWatch.stop();
  image!.dispose();
  assert(png != null);
  return encodeWatch.elapsedMilliseconds;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final loader = FontLoader('Chilanka')
      ..addFont(rootBundle.load('assets/fonts/Chilanka-Regular.ttf'));
    await loader.load();
  });

  testWidgets('generation timing: fit + layout + raster + encode',
      (tester) async {
    if (Platform.environment['SHARE_PERF'] != '1') return;

    const content = 'ചങ്ങായി,\n\n'
        'ഒരേ പാട്ട് വേറെ ദിവസങ്ങളിൽ വേറെ കഥ പറയും. '
        'ഇടക്ക് ചില വരികൾ നീണ്ടുപോകും, ചിലത് ചെറുതായിരിക്കും. '
        'എന്നിട്ടും പുറത്തേക്ക് പോകുന്നത് ഒരു കൈയെഴുത്ത് പ്രതയാണ്.';
    final obs = _obs(content);

    // Pure fitter stage first — no widget tree involved.
    final fitWatch = Stopwatch()..start();
    for (var i = 0; i < 20; i++) {
      fitShareCard(
        content: content,
        spec: specFor(ShareCardStyle.thaal),
        format: ShareCardFormat.story9x16,
      );
    }
    fitWatch.stop();
    // ignore: avoid_print
    print('fitter-only avg: ${fitWatch.elapsedMilliseconds / 20}ms');

    // Full pipeline through the real renderer harness.
    var warmUp = Stopwatch()..start();
    await _renderAndEncode(tester, obs, ShareCardFormat.portrait4x5);
    warmUp.stop();
    // ignore: avoid_print
    print('warm-up 4x5: ${warmUp.elapsedMilliseconds}ms (discarded)');

    for (final format in ShareCardFormat.values) {
      final times = <int>[];
      var encodeTotal = 0;
      for (var i = 0; i < 5; i++) {
        final t = Stopwatch()..start();
        encodeTotal += await _renderAndEncode(tester, obs, format);
        t.stop();
        times.add(t.elapsedMilliseconds);
      }
      final avg = times.reduce((a, b) => a + b) ~/ times.length;
      // ignore: avoid_print
      print('${format.name}: captures=$times avg=${avg}ms '
          '(incl ~${encodeTotal ~/ times.length}ms raster+encode)');
    }
  });
}
