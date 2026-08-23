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
/// Harness shape, learned the hard way: one capture per registered test.
/// Repumping a fresh widget tree and recapturing inside one test body can
/// deadlock the tester isolate; per-combo tests keep progress visible,
/// failures isolated, and every capture on the proven path.

// Runtime check, not bool.fromEnvironment: the launch convention for the
// other share-card gates (SHARE_PERF, SHARE_CARD_PNG) is plain env vars,
// which never reach the compiler as --dart-define values.
final _qaEnabled = Platform.environment['SHARE_CARD_QA'] == '1';

/// Distinguishes our capture target from framework-inserted boundaries.
const _captureKey = ValueKey('share-card-qa-capture');

final _manifest = <Map<String, String>>[];

List<Observation> _loadSorted() {
  final parsed = (jsonDecode(
            File('assets/content.json').readAsStringSync(),
          ) as List)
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
  return parsed;
}

String _safeId(Observation o) =>
    o.id.replaceAll(RegExp(r'[^0-9a-zA-Z]'), '_');

int _writtenLength(String content) =>
    content.replaceAll(RegExp(r'\s'), '').length;

void main() {
  final observations = <Observation>[];
  {
    final parsed = _loadSorted();

    // Stratified sample of 30: 10 short / 10 medium / 10 long, spread by
    // striding through each third of the length-sorted list.
    void takeBand(int start, int end, int count) {
      final step = (end - start) ~/ count;
      for (var k = 0; k < count; k++) {
        observations.add(parsed[start + k * step]);
      }
    }

    final third = parsed.length ~/ 3;
    takeBand(0, third, 10);
    takeBand(third, third * 2, 10);
    takeBand(third * 2, parsed.length, 10);

    // Categories missing from the sample swap in their shortest member so
    // all six appear somewhere in the matrix.
    final present = observations.map((o) => o.category).toSet();
    var slot = 0;
    for (final category
        in parsed.map((o) => o.category).toSet().difference(present)) {
      observations[slot] = parsed.firstWhere((o) => o.category == category);
      slot = (slot + 1) % observations.length;
    }
  }

  Future<ui.Image> capture(WidgetTester tester, Observation obs,
      ShareCardStyle style, ShareCardFormat format) async {
    tester.view.physicalSize = const Size(1200, 2200);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(
      MaterialApp(
        home: SingleChildScrollView(
          child: Center(
            child: RepaintBoundary(
              key: _captureKey,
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
      find.byKey(_captureKey),
    );
    return (await tester.runAsync(() => boundary.toImage()))!;
  }

  for (final obs in observations) {
    group('matrix ${_safeId(obs)} (${obs.category})', () {
      final id = _safeId(obs);

      setUp(() {
        if (_qaEnabled) {
          Directory('build/share_card_qa').createSync(recursive: true);
        }
      });

      for (final style in ShareCardStyle.pickerOrder) {
        for (final format in ShareCardFormat.values) {
          testWidgets('${style.name} ${format.name}', (tester) async {
            if (!_qaEnabled) return;

            final image =
                await capture(tester, obs, style, format);
            expect(image.width, format.pixelWidth);
            expect(image.height, format.pixelHeight);

            final data = await tester.runAsync<ByteData?>(
              () => image.toByteData(format: ui.ImageByteFormat.png),
            );
            image.dispose();

            // Sync write: async file IO stalls inside the test's fake-async
            // zone — the same reason every harness here writes sync.
            File(
              'build/share_card_qa/${id}_${style.name}_${format.name}.png',
            ).writeAsBytesSync(data!.buffer.asUint8List(), flush: true);
          });
        }
      }

      testWidgets('recorded', (tester) async {
        if (!_qaEnabled) return;
        _manifest.add({
          'id': obs.id,
          'category': obs.category,
          'writtenLength': '${_writtenLength(obs.content)}',
        });
        // ignore: avoid_print
        print('qa-matrix: done $id (${_manifest.length}/30)');
      });
    });
  }

  setUpAll(() async {
    final loader = FontLoader('Chilanka')
      ..addFont(rootBundle.load('assets/fonts/Chilanka-Regular.ttf'));
    await loader.load();
  });

  tearDownAll(() {
    if (!_qaEnabled) return;
    if (_manifest.isEmpty) return;

    final buf = StringBuffer()
      ..writeln('<html><head><meta charset="utf-8"><title>Share card QA'
          '</title><style>body{background:#222;color:#eee;font-family:sans}'
          'img{width:216px;margin:4px;border:1px solid #555}h2{margin:'
          '18px 4px 4px}</style></head><body>');
    for (final m in _manifest) {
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
