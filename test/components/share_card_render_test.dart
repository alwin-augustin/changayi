import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:changayi/components/patterns/share_card.dart';
import 'package:changayi/composition/vocabulary.dart';
import 'package:changayi/models/observation.dart';
import 'package:changayi/models/presentation.dart';

Observation _makeObs(
  String text, {
  PresentationMetadata? presentation,
}) {
  return Observation(
    id: '2026-07-17',
    publishDate: '2026-07-17',
    content: text,
    category: 'notice',
    tags: const [],
    createdAt: DateTime(2026, 7, 17),
    updatedAt: DateTime(2026, 7, 17),
    presentation: presentation,
  );
}

PresentationMetadata _meta(CompositionFamily family, {int variation = 0}) {
  return PresentationMetadata(
    version: 1,
    family: family.name,
    density: 'medium',
    scale: 'medium',
    alignment: 'left',
    position: 'center',
    lineSpacing: 'normal',
    accent: 'none',
    variation: variation,
  );
}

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

  Future<ui.Image> capture(
    WidgetTester tester,
    Observation observation, {
    ShareMood mood = ShareMood.paper,
  }) async {
    final key = GlobalKey();
    tester.view.physicalSize = const Size(1200, 4000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: SingleChildScrollView(
          child: Center(
            child: RepaintBoundary(
              key: key,
              child: ShareCard(
                observation: observation,
                seed: '2026-07-17',
                mood: mood,
              ),
            ),
          ),
        ),
      ),
    );

    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    return boundary.toImage(pixelRatio: ShareCard.pixelRatio);
  }

  Future<void> writeIfRequested(ui.Image image, String suffix) async {
    final outPath = Platform.environment['SHARE_CARD_PNG'];
    if (outPath == null) return;
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    final path = outPath.endsWith('.png')
        ? outPath.replaceFirst(RegExp(r'\.png$'), '_$suffix.png')
        : '${outPath}_$suffix.png';
    File(path).writeAsBytesSync(png!.buffer.asUint8List());
  }

  Future<List<int>> sheetPixel(ui.Image image) async {
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final rgba = bytes!.buffer.asUint8List();
    final i = ((image.height ~/ 2) * image.width + 100) * 4;
    return [rgba[i], rgba[i + 1], rgba[i + 2], rgba[i + 3]];
  }

  testWidgets('renders at 1080px width', (tester) async {
    await tester.runAsync(() async {
      final image = await capture(
        tester,
        _makeObs('മഴ പെയ്യുന്നു.\nആരും കാണുന്നില്ല.\nഎന്നിട്ടും പെയ്യുന്നു.'),
      );
      expect(image.width, ShareCard.outputWidth);
      expect(image.height, greaterThan(0));
      image.dispose();
    });
  });

  testWidgets('gives a short observation a near-square slip', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final image = await capture(tester, _makeObs('മഴ പെയ്യുന്നു.'));
      final ratio = image.height / image.width;
      expect(ratio, greaterThan(0.7));
      expect(ratio, lessThan(1.3));
      image.dispose();
    });
  });

  testWidgets('grows to fit a long observation instead of cutting it', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final short = await capture(tester, _makeObs('മഴ പെയ്യുന്നു.'));
      final long = await capture(
        tester,
        _makeObs(
          'ഇന്ന് രാവിലെ ജനലിലൂടെ പുറത്തേക്ക് നോക്കിയപ്പോൾ മഴ പതുക്കെ പെയ്യുന്നത് കണ്ടു.\n'
          'ആരും കാണുന്നില്ലെങ്കിലും മരങ്ങൾക്കും ഇലകൾക്കും മുകളിൽ അത് തുടർന്നു പെയ്തുകൊണ്ടിരുന്നു.\n'
          'എന്നിട്ടും ഒരു പരാതിയുമില്ലാതെ, ഒരു കാഴ്ചക്കാരനുമില്ലാതെ അത് പെയ്തു തീർന്നു.\n'
          'ഒരു ദിവസം കൂടി അങ്ങനെ പതുക്കെ കടന്നുപോയി, ആരും ശ്രദ്ധിക്കാതെ.\n'
          'നാളെയും അത് ഇതുപോലെ തന്നെ പെയ്യുമായിരിക്കും.',
        ),
      );
      expect(tester.takeException(), isNull);
      expect(long.height, greaterThan(short.height));
      short.dispose();
      long.dispose();
    });
  });

  testWidgets('charcoal writes the same slip on a shaded sheet', (
    tester,
  ) async {
    await tester.runAsync(() async {
      const text = 'മഴ പെയ്യുന്നു.\nആരും കാണുന്നില്ല.';
      final paper = await capture(tester, _makeObs(text));
      final charcoal =
          await capture(tester, _makeObs(text), mood: ShareMood.charcoal);

      expect(charcoal.width, paper.width);
      expect(charcoal.height, paper.height);

      final light = await sheetPixel(paper);
      final dark = await sheetPixel(charcoal);
      expect(light[3], 255, reason: 'the sheet is opaque');
      expect(dark[3], 255, reason: 'the sheet is opaque');
      expect(light[0], greaterThan(200), reason: 'paper stock is warm and pale');
      expect(dark[0], lessThan(90), reason: 'charcoal is a shaded sheet');

      await writeIfRequested(charcoal, 'charcoal');
      paper.dispose();
      charcoal.dispose();
    });
  });

  testWidgets('null presentation renders with balanced fallback', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final image = await capture(
        tester,
        _makeObs('മഴ പെയ്യുന്നു.', presentation: null),
      );
      expect(image.width, ShareCard.outputWidth);
      expect(image.height, greaterThan(0));
      image.dispose();
    });
  });

  group('deterministic output', () {
    testWidgets('same input produces same pixel dimensions', (
      tester,
    ) async {
      await tester.runAsync(() async {
        const text = 'മഴ പെയ്യുന്നു.';
        final a = await capture(tester, _makeObs(text));
        final b = await capture(tester, _makeObs(text));
        expect(b.width, a.width);
        expect(b.height, a.height);
        a.dispose();
        b.dispose();
      });
    });
  });
}
