import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:changayi/models/observation.dart';
import 'package:changayi/share_card/domain/share_card_format.dart';
import 'package:changayi/share_card/domain/share_card_spec.dart';
import 'package:changayi/share_card/domain/share_card_style.dart';
import 'package:changayi/share_card/rendering/share_card_view.dart';

/// Renders real bundled observations through [ShareCardView] and writes
/// PNGs — the visual-tuning and QA harness behind issues #29/#34/#35.
///
/// No-op unless SHARE_SAMPLES_OUT is set:
///   SHARE_SAMPLES_OUT=/tmp/samples \
///   SHARE_SAMPLES_SPEC="thaal:4x5" \
///   flutter test test/share_card/sample_sheet_test.dart
///
/// SHARE_SAMPLES_SPEC is comma-separated style:format pairs where style is
/// a ShareCardStyle name (or "all") and format is "4x5", "9x16", or "all".
/// SHARE_SAMPLES_DARK=1 renders dark paper instead of light.

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    for (final family in [
      ('Chilanka', ['assets/fonts/Chilanka-Regular.ttf']),
      ('Manjari', [
        'assets/fonts/Manjari-Regular.ttf',
        'assets/fonts/Manjari-Bold.ttf',
      ]),
    ]) {
      final loader = FontLoader(family.$1);
      for (final asset in family.$2) {
        loader.addFont(rootBundle.load(asset));
      }
      await loader.load();
    }
  });

  Future<ui.Image> capture(WidgetTester tester, ShareCardView card) async {
    final key = GlobalKey();
    tester.view.physicalSize = const Size(1200, 2200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: SingleChildScrollView(
          child: Center(child: RepaintBoundary(key: key, child: card)),
        ),
      ),
    );
    await tester.pump();
    // Let the async-decoded logo settle before rasterizing (see view tests).
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();
    await tester.pump();
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    return (await tester.runAsync<ui.Image?>(() => boundary.toImage()))!;
  }

  testWidgets('sample sheet', (tester) async {
    final outDir = Platform.environment['SHARE_SAMPLES_OUT'];
    if (outDir == null) {
      return;
    }
    final specArg = Platform.environment['SHARE_SAMPLES_SPEC'] ?? 'all:4x5';
    final dark = Platform.environment['SHARE_SAMPLES_DARK'] == '1';
    final surface =
        dark ? ShareCardSurface.dark : ShareCardSurface.light;
    final surfaceTag = dark ? 'dark' : 'light';

    final raw =
        jsonDecode(await rootBundle.loadString('assets/content.json')) as List;
    final observations = raw.map((e) {
      final j = e as Map<String, dynamic>;
      return Observation(
        id: j['date'] as String,
        publishDate: j['date'] as String,
        content: j['content'] as String,
        category: (j['category'] ?? 'notice') as String,
        tags: const [],
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
      );
    }).toList(growable: false)
      ..sort((a, b) => a.content.length.compareTo(b.content.length));

    // Representative spread: 5 shortest, 5 longest, and an even stride
    // between — enough length + glyph variety per sheet without 360 files
    // every run.
    final picked = <Observation>[
      ...observations.take(5),
      for (var i = 0; i < 30; i++)
        observations[((i + 1) * observations.length ~/ 31).round()],
      ...observations.skip(observations.length - 5),
    ];

    final styles = specArg.split(':').first == 'all'
        ? ShareCardStyle.pickerOrder
        : specArg
            .split(':')[0]
            .split(',')
            .map((s) => ShareCardStyle.values.byName(s))
            .toList();
    final formats = <ShareCardFormat>{
      if (specArg.contains('9x16')) ShareCardFormat.story9x16,
      if (specArg.contains('4x5')) ShareCardFormat.portrait4x5,
      if (!specArg.contains('9x16') && !specArg.contains('4x5'))
        ShareCardFormat.portrait4x5,
    };

    var n = 0;
    for (final format in formats) {
      for (final style in styles) {
        for (var i = 0; i < picked.length; i++) {
          final obs = picked[i];
          // ignore: avoid_print
          print('sample $n: ${style.name} ${format.name} ${obs.id}');
          final image = await capture(
            tester,
            ShareCardView(
              observation: obs,
              style: style,
              format: format,
              surface: surface,
            ),
          );
          final png = await tester.runAsync<ByteData?>(
            () => image.toByteData(format: ui.ImageByteFormat.png),
          );
          image.dispose();

          final dir = Directory('$outDir/${format.name}/${style.name}')
            ..createSync(recursive: true);
          final tag = obs.id.replaceAll('-', '');
          final file = File(
            '${dir.path}/${style.name}_${format.name}_${surfaceTag}_'
            '${i.toString().padLeft(2, '0')}_$tag.png',
          );
          // Sync I/O: real async futures never complete under the test
          // binding's fake-async zone.
          file.writeAsBytesSync(png!.buffer.asUint8List());
          n++;
        }
      }
    }
    // ignore: avoid_print
    print('wrote $n samples to $outDir');
  });
}
