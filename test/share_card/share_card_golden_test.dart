import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:changayi/models/observation.dart';
import 'package:changayi/share_card/domain/share_card_format.dart';
import 'package:changayi/share_card/domain/share_card_style.dart';
import 'package:changayi/share_card/rendering/observation_layout.dart';
import 'package:changayi/share_card/rendering/share_card_view.dart';
import 'package:changayi/share_card/rendering/text_fitter.dart';
import 'package:changayi/share_card/styles/share_card_styles.dart';

/// Visual-regression harness for [ShareCardView] (issue #34).
///
/// Rendering is deterministic, so any future renderer change shows up as an
/// obvious golden diff. Committed goldens live under `goldens/`; regenerate
/// deliberately after reviewing a rendered change:
///
///   SHARE_CARD_PNG=1 flutter test test/share_card/share_card_golden_test.dart
///
/// Golden *comparison* runs always (pixel-level, small tolerance for
/// cross-platform raster differences); writing is opt-in so ordinary test
/// runs never touch the repo.
bool get _writeGoldens => Platform.environment['SHARE_CARD_PNG'] == '1';
const _goldenDir = 'goldens';

Observation _obs(
  String content, {
  String id = '2026-08-22',
}) =>
    Observation(
      id: id,
      publishDate: '2026-08-22',
      content: content,
      category: 'notice',
      tags: const [],
      createdAt: DateTime(2026, 8, 22),
      updatedAt: DateTime(2026, 8, 22),
    );

Future<ui.Image> _capture(WidgetTester tester, ShareCardView card) async {
  final key = GlobalKey();
  tester.view.physicalSize = const Size(1200, 2200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      home: SingleChildScrollView(
        child: Center(
          child: RepaintBoundary(key: key, child: card),
        ),
      ),
    ),
  );
  await tester.pump();
  // The logo is an async-decoded asset; give the real event loop time to
  // finish decoding, then flush the frames it schedules. Otherwise the
  // capture races the decoder and pixels vary run to run.
  // (runAsync calls must stay sequential, never nested.)
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 200)),
  );
  await tester.pump();
  await tester.pump();

  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await tester.runAsync<ui.Image?>(() => boundary.toImage());
  return image ??
      (throw StateError('RepaintBoundary capture produced no image'));
}

Future<ByteData> _encodePng(ui.Image image) async {
  final data = await TestWidgetsFlutterBinding.instance.runAsync<ByteData?>(
    () => image.toByteData(format: ui.ImageByteFormat.png),
  );
  return data ?? (throw StateError('PNG encoding produced no data'));
}

/// Decodes PNG bytes back to raw RGBA pixels for tolerant comparison.
Future<Uint8List> _decodeRgba(ByteData png, int expectedW, int expectedH) async {
  final codec = await TestWidgetsFlutterBinding.instance
      .runAsync<ui.Codec>(() => ui.instantiateImageCodec(
            png.buffer.asUint8List(),
          ));
  final frame = await TestWidgetsFlutterBinding.instance
      .runAsync<ui.FrameInfo>(() => codec!.getNextFrame());
  final image = frame!.image;
  expect(image.width, expectedW, reason: 'golden width drift');
  expect(image.height, expectedH, reason: 'golden height drift');
  final data = await TestWidgetsFlutterBinding.instance.runAsync<ByteData?>(
    () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
  );
  image.dispose();
  codec!.dispose();
  return data!.buffer.asUint8List();
}

/// True when [a] and [b] are pixel-identical within raster noise: every
/// channel within 2/255, and at most 0.05% of pixels deviating at all.
bool _pixelsClose(Uint8List a, Uint8List b, {required int w, required int h}) {
  if (a.length != b.length) return false;
  var deviating = 0;
  final budget = (w * h * 0.0005).ceil();
  for (var i = 0; i < a.length; i++) {
    final d = a[i] - b[i];
    if (d > 2 || d < -2) {
      deviating++;
      if (deviating > budget) return false;
    }
  }
  return true;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final loader = FontLoader('Chilanka')
      ..addFont(rootBundle.load('assets/fonts/Chilanka-Regular.ttf'));
    await loader.load();
  });

  // The canonical observation used for the golden matrix: greeting pause,
  // mid-length lines, terminal punctuation.
  const canonicalContent = 'ചങ്ങായി,\n\n'
      'ഒരേ പാട്ട്\n'
      'വേറെ ദിവസങ്ങളിൽ\n'
      'വേറെ കഥ പറയും.';

  Future<void> expectComboMatchesGolden(
    WidgetTester tester, {
    required String name,
    required Observation observation,
    required ShareCardStyle style,
    required ShareCardFormat format,
    ShareCardSurface surface = ShareCardSurface.light,
  }) async {
    final image = await _capture(
      tester,
      ShareCardView(
        observation: observation,
        style: style,
        format: format,
        surface: surface,
      ),
    );
    expect(image.width, format.pixelWidth, reason: name);
    expect(image.height, format.pixelHeight, reason: name);

    final png = await _encodePng(image);
    image.dispose();

    final file = File('$_goldenDir/$name.png');
    if (_writeGoldens) {
      Directory(_goldenDir).createSync(recursive: true);
      file.writeAsBytesSync(png.buffer.asUint8List(), flush: true);
      return;
    }

    expect(
      file.existsSync(),
      isTrue,
      reason: 'Missing golden $name.png — regenerate with '
          'SHARE_CARD_PNG=1 flutter test '
          'test/share_card/share_card_golden_test.dart',
    );

    final actual = await _decodeRgba(png, format.pixelWidth, format.pixelHeight);
    final goldenBytes = file.readAsBytesSync();
    final goldenPng = await _decodeRgba(
      ByteData.sublistView(goldenBytes),
      format.pixelWidth,
      format.pixelHeight,
    );
    expect(
      _pixelsClose(actual, goldenPng,
          w: format.pixelWidth, h: format.pixelHeight),
      isTrue,
      reason: '$name.png drifted from its golden — rerender and review the '
          'diff before committing.',
    );
  }

  testWidgets('every style × format × surface combo matches its golden',
      (tester) async {
    for (final style in ShareCardStyle.pickerOrder) {
      for (final format in ShareCardFormat.values) {
        for (final surface in ShareCardSurface.values) {
          await expectComboMatchesGolden(
            tester,
            name: '${style.name}-${format.name}-${surface.name}',
            observation: _obs(canonicalContent),
            style: style,
            format: format,
            surface: surface,
          );
        }
      }
    }
  });

  group('edge cases stay on the fixed canvas', () {
    const cases = <String, String>{
      'empty': '',
      'whitespace-only': '   \n\n  \n ',
      // One unbroken ~200-character Malayalam word: worst-case wrapping.
      'single-long-word':
          'അത്യന്താപേക്ഷികമായിട്ടുപോലും വ്യതിപ്രകാശിപ്പിക്കപ്പെട്ടുകൊണ്ടിരിക്കുന്ന',
      // Chillu letters and punctuation-heavy lines.
      'chillu-punctuation':
          'അവൻ,\n\n"എന്തോ?" എന്നു ചോദിച്ചു; ഉത്തരം ഇല്ലായിരുന്നു!\n'
              '(അതും ശരി.) — പക്ഷേ അറിയാമായിരുന്നിട്ടും…',
      // No greeting prefix — the composition starts directly.
      'no-greeting':
          'ഇന്ന് മഴ വന്നില്ല.\nആകാശം ചാരനിറമായിരുന്നു.\n\nഎങ്കിലും നല്ല ദിവസം.',
    };

    cases.forEach((name, content) {
      testWidgets(name, (tester) async {
        final obs = _obs(content);
        final image = await _capture(
          tester,
          ShareCardView(observation: obs),
        );
        expect(image.width, ShareCardFormat.portrait4x5.pixelWidth,
            reason: name);
        expect(image.height, ShareCardFormat.portrait4x5.pixelHeight,
            reason: name);

        // Real observations never trip the absolute floor (fitter contract).
        final fitted = fitShareCard(
          content: content,
          spec: specFor(ShareCardStyle.defaultStyle),
          format: ShareCardFormat.portrait4x5,
        );
        expect(fitted.overflowed, isFalse, reason: name);
        image.dispose();
      });
    });
  });

  testWidgets(
    'text never enters the footer safe area (fitter bounds + pixel scan)',
    (tester) async {
      const content = 'ചങ്ങായി,\n\n'
          'ഒരേ പാട്ട് വേറെ ദിവസങ്ങളിൽ വേറെ കഥ പറയും. '
          'ഇടക്ക് ചില വരികൾ നീണ്ടുപോകും, ചിലത് ചെറുതായിരിക്കും. '
          'എന്നിട്ടും പുറത്തേക്ക് പോകുന്നത് ഒരു കൈയെഴുത്ത് പ്രതയാണ്.';
      final obs = _obs(content);

      const format = ShareCardFormat.portrait4x5;
      final spec = specFor(ShareCardStyle.thaal);
      final fitted = fitShareCard(
        content: content,
        spec: spec,
        format: format,
      );

      // Fitter bounds: block top + measured group heights + gaps must end
      // above the reserved footer strip.
      final canvasH = format.height;
      final footerTop = canvasH - spec.footerSafeArea.pxOf(canvasH);
      var blockBottom = fitted.blockTop;
      for (var i = 0; i < fitted.gaps.length; i++) {
        blockBottom += fitted.gaps[i];
      }
      // Measured height of the whole block at fitted type settings, using
      // the same measurement the fitter itself relies on.
      final layout = EditorialLayout.parse(content);
      for (final g in layout.groups) {
        blockBottom += _measureGroup(g.text, fitted.fontSize, fitted.lineHeight,
            fitted.columnWidth);
      }
      expect(blockBottom, lessThanOrEqualTo(footerTop));

      // Pixel confirmation on the rendered card: no ink-dark pixels in the
      // footer strip outside the logo's own footprint.
      final image = await _capture(
        tester,
        ShareCardView(observation: obs, style: ShareCardStyle.thaal),
      );
      final rgba = await TestWidgetsFlutterBinding.instance
          .runAsync<ByteData?>(() => image.toByteData(
                format: ui.ImageByteFormat.rawRgba,
              ));
      final px = rgba!.buffer.asUint8List();
      final w = image.width;
      final h = image.height;
      image.dispose();

      final palette = spec.paletteFor(ShareCardSurface.light);
      final inkLum = palette.ink.computeLuminance();
      bool isInkLike(int r, int g, int b) {
        // Distance from paper toward ink, normalized; grain never gets
        // anywhere near this dark.
        final lum = _srgbLuminance(r, g, b);
        return (lum - inkLum).abs() < 0.20 && lum < 0.45;
      }

      final hMarginPx = spec.hMargin.pxOf(format.width);
      final logoLeft =
          (w - hMarginPx - spec.logoSize - 8).clamp(0, w).toInt();
      final logoBottomPx =
          (spec.footerSafeArea.pxOf(canvasH) * 0.55 + spec.logoSize + 8)
              .clamp(0, h)
              .toInt();

      var offenders = 0;
      for (var y = footerTop.ceil(); y < h; y++) {
        for (var x = 0; x < w; x++) {
          // Skip the logo's corner: that ink belongs there.
          if (y >= h - logoBottomPx && x >= logoLeft) continue;
          final o = (y * w + x) * 4;
          if (isInkLike(px[o], px[o + 1], px[o + 2])) offenders++;
        }
      }
      expect(offenders, 0, reason: 'ink-like pixels found in footer strip');
    },
  );
}

double _srgbLuminance(int r, int g, int b) {
  double ch(int v) {
    final c = v / 255.0;
    return c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * ch(r) + 0.7152 * ch(g) + 0.0722 * ch(b);
}

double _measureGroup(String text, double fontSize, double lineHeight,
    double maxWidth) {
  final tp = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: 'Chilanka',
        fontSize: fontSize,
        height: lineHeight,
      ),
    ),
    textDirection: TextDirection.ltr,
    maxLines: null,
  )..layout(maxWidth: maxWidth);
  final height = tp.height;
  tp.dispose();
  return height;
}
