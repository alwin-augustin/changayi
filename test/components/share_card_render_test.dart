import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:changayi/components/patterns/share_card.dart';

/// Renders the ShareCard with the real fonts and captures it exactly the way
/// ShareUtils does, asserting the shared PNG is the slip alone: fixed width,
/// transparent margins, a square-or-portrait shape for short observations,
/// and a height that grows so long ones are never cut. When SHARE_CARD_PNG is
/// set, also writes the captures there for visual review, suffixed by mood.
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
    String text, {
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
                text: text,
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

  /// A pixel well inside the left edge of the slip, clear of the writing.
  Future<List<int>> sheetPixel(ui.Image image) async {
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final rgba = bytes!.buffer.asUint8List();
    final i = ((image.height ~/ 2) * image.width + 100) * 4;
    return [rgba[i], rgba[i + 1], rgba[i + 2], rgba[i + 3]];
  }

  testWidgets('captures the slip with transparent margins', (tester) async {
    // Real async: image capture and PNG encode run outside the test's fake
    // event loop, otherwise the tester process never winds down.
    await tester.runAsync(() async {
      final image = await capture(
        tester,
        'മഴ പെയ്യുന്നു.\nആരും കാണുന്നില്ല.\nഎന്നിട്ടും പെയ്യുന്നു.',
      );
      expect(image.width, ShareCard.width);
      expect(image.height, greaterThan(0));

      // The margins are the background: fully transparent, no desk colour.
      final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      final rgba = bytes!.buffer.asUint8List();
      int alphaAt(int x, int y) => rgba[(y * image.width + x) * 4 + 3];
      expect(alphaAt(0, 0), 0);
      expect(alphaAt(image.width - 1, 0), 0);
      expect(alphaAt(0, image.height - 1), 0);
      expect(alphaAt(image.width - 1, image.height - 1), 0);

      await writeIfRequested(image, 'paper');
      image.dispose();
    });
  });

  testWidgets('gives a short observation a square slip, not a letterbox', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final image = await capture(tester, 'മഴ പെയ്യുന്നു.');
      // One line of writing alone would leave a wide, top-heavy card. The
      // minimum reading height holds the slip at roughly its own width, the
      // shape that survives both a feed and a chat thumbnail.
      final ratio = image.height / image.width;
      expect(ratio, greaterThan(0.9));
      expect(ratio, lessThan(1.2));
      image.dispose();
    });
  });

  testWidgets('grows to fit a long observation instead of cutting it', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final short = await capture(tester, 'മഴ പെയ്യുന്നു.');
      final long = await capture(
        tester,
        'ഇന്ന് രാവിലെ ജനലിലൂടെ പുറത്തേക്ക് നോക്കിയപ്പോൾ മഴ പതുക്കെ പെയ്യുന്നത് കണ്ടു.\n'
        'ആരും കാണുന്നില്ലെങ്കിലും മരങ്ങൾക്കും ഇലകൾക്കും മുകളിൽ അത് തുടർന്നു പെയ്തുകൊണ്ടിരുന്നു.\n'
        'എന്നിട്ടും ഒരു പരാതിയുമില്ലാതെ, ഒരു കാഴ്ചക്കാരനുമില്ലാതെ അത് പെയ്തു തീർന്നു.\n'
        'ഒരു ദിവസം കൂടി അങ്ങനെ പതുക്കെ കടന്നുപോയി, ആരും ശ്രദ്ധിക്കാതെ.\n'
        'നാളെയും അത് ഇതുപോലെ തന്നെ പെയ്യുമായിരിക്കും.',
      );
      // No overflow errors, and the slip grew to hold the whole text.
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
      final paper = await capture(tester, text);
      final charcoal = await capture(tester, text, mood: ShareMood.charcoal);

      // Same object, same measurements — only the material changes.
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
}
