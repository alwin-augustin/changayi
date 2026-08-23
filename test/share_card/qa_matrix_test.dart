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

/// Visual QA matrix for issue #35: renders a representative observation
/// sample across every style × format combination so a human (or vision
/// pass) can check the spec §49 checklist — typography, composition,
/// branding, philosophy, material.
///
/// No-op unless SHARE_CARD_QA=1:
///
///   SHARE_CARD_QA=1 flutter test test/share_card/qa_matrix_test.dart
///
/// Writes PNGs to build/share_card_qa/ (never committed) plus an
/// `index.html` contact sheet grouping each observation's six styles.
///
/// One [testWidgets] per observation: capturing more than once *per test*
/// is fine, but the whole matrix in a single test body outruns the default
/// 10-minute ceiling; per-observation tests keep failures isolated and
/// progress visible.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final observations = <Observation>[];
  final manifest = <Map<String, String>>[];

  setUpAll(() async {
    final loader = FontLoader('Chilanka')
      ..addFont(rootBundle.load('assets/fonts/Chilanka-Regular.ttf'));
    await loader.load();

    final raw =
        await File('assets/content.json').readAsString();
    final parsed = (jsonDecode(raw) as List)
        .map((e) => Observation(
              id: e['date'] as String,
              publishDate: e['date'] as String,
              content: e['content'] as String,
              category: e['category'] as String? ?? 'notice',
              tags: (e['tags'] as List?)?.cast<String>() ?? const [],
              createdAt: DateTime.parse('${e['date']}T09:00:00'),
              updatedAt: DateTime.parse('${e['date']}T09:00:00'),
            ))
        .toList()
      ..sort((a, b) {
        final byLen = a.content
            .replaceAll(RegExp(r'\s'), '')
            .length
            .compareTo(b.content.replaceAll(RegExp(r'\s'), '').length);
        return byLen != 0 ? byLen : a.id.compareTo(b.id);
      });

    // Stratified sample of 30: 10 short / 10 medium / 10 long, spread by
    // striding through each third of the length-sorted list. Categories
    // missing from the sample then swap in their shortest member so all
    // six appear.
    void takeBand(int start, int end, int count) {
      final span = end - start;
      final step = span ~/ count;
      for (var k = 0; k < count; k++) {
        observations.add(parsed[start + k * step]);
      }
    }

    final third = parsed.length ~/ 3;
    takeBand(0, third, 10);
    takeBand(third, third * 2, 10);
    takeBand(third * 2, parsed.length, 10);

    final present = observations.map((o) => o.category).toSet();
    for (final category
        in parsed.map((o) => o.category).toSet().difference(present)) {
      observations[0] =
          parsed.firstWhere((o) => o.category == category);
    }
  });

  String safeId(Observation o) => o.id.replaceAll(RegExp(r'[^0-9a-zA-Z]'), '_');

  for (final obs in observations) {
    testWidgets(
      'matrix ${safeId(obs)} (${obs.category})',
      (tester) async {
        if (Platform.environment['SHARE_CARD_QA'] != '1') return;

        tester.view.physicalSize = const Size(1200, 2200);
        tester.view.devicePixelRatio = 1.0;

        final outDir = Directory('build/share_card_qa');
        if (!outDir.existsSync()) outDir.createSync(recursive: true);

        for (final style in ShareCardStyle.pickerOrder) {
          for (final format in ShareCardFormat.values) {
            await tester.pumpWidget(
              MaterialApp(
                home: SingleChildScrollView(
                  child: Center(
                    child: RepaintBoundary(
                      child: ShareCardView(
                        observation: obs,
                        style: style,
                        format: format,
                        surface: ShareCardSurface.light,
                      ),
                    ),
                  ),
                ),
              ),
            );
            await tester.pump();
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 80)),
            );
            await tester.pump();

            final boundary = tester.renderObject<RenderRepaintBoundary>(
              find.byType(RepaintBoundary),
            );
            final image =
                await tester.runAsync(() => boundary.toImage());
            final data = await tester.runAsync<ByteData?>(
              () => image!.toByteData(format: ui.ImageByteFormat.png),
            );
            expect(image!.width, format.pixelWidth);
            expect(image.height, format.pixelHeight);

            final file = File(
              '${outDir.path}/${safeId(obs)}_${style.name}_${format.name}.png',
            );
            await file.writeAsBytes(data!.buffer.asUint8List(), flush: true);
            image.dispose();
          }
        }

        manifest.add({
          'id': obs.id,
          'category': obs.category,
          'writtenLength':
              '${obs.content.replaceAll(RegExp(r'\s'), '').length}',
        });
        // ignore: avoid_print
        print('qa-matrix: done ${safeId(obs)} (${manifest.length}/30)');
      },
      timeout: const Timeout(Duration(minutes: 20)),
    );
  }

  tearDownAll(() {
    if (Platform.environment['SHARE_CARD_QA'] != '1') return;
    if (manifest.isEmpty) return;

    final buf = StringBuffer()
      ..writeln('<html><head><meta charset="utf-8"><title>Share card QA'
          '</title><style>body{background:#222;color:#eee;font-family:sans}'
          'img{width:216px;margin:4px;border:1px solid #555}h2{margin:'
          '18px 4px 4px}</style></head><body>');
    for (final m in manifest) {
      final id = (m['id'] ?? '').replaceAll(RegExp(r'[^0-9a-zA-Z]'), '_');
      buf.writeln('<h2>${m['id']} — ${m['category']} '
          '(${m['writtenLength']} chars)</h2><div>');
      for (final style in ShareCardStyle.pickerOrder) {
        buf.writeln('<img src="${id}_${style.name}_portrait4x5.png" '
            'title="$style 4:5">');
      }
      buf.writeln('</div>');
    }
    buf.writeln('</body></html>');
    File('build/share_card_qa/index.html').writeAsStringSync(buf.toString());
    // ignore: avoid_print
    print('qa-matrix: contact sheet at build/share_card_qa/index.html');
  });
}
