import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:changayi/components/patterns/share_card.dart';

/// Renders the ShareCard with the real fonts and captures it exactly the way
/// ShareUtils does, asserting the shared PNG is the torn slip alone: fixed
/// width, transparent margins, and a height that grows so long observations
/// are never cut. When SHARE_CARD_PNG is set, also writes the capture there
/// for visual review.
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

  Future<ui.Image> capture(WidgetTester tester, String text) async {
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
                date: DateTime(2026, 7, 17),
                seed: '2026-07-17',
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

      final outPath = Platform.environment['SHARE_CARD_PNG'];
      if (outPath != null) {
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File(outPath).writeAsBytesSync(png!.buffer.asUint8List());
      }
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
        'എന്നിട്ടും ഒരു പരാതിയുമില്ലാതെ, ഒരു കാഴ്ചക്കാരനുമില്ലാതെ അത് പെയ്തു തീർന്നു.',
      );
      // No overflow errors, and the slip grew to hold the whole text.
      expect(tester.takeException(), isNull);
      expect(long.height, greaterThan(short.height));
      short.dispose();
      long.dispose();
    });
  });
}
