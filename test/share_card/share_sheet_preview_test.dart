import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:changayi/components/patterns/share_sheet.dart';
import 'package:changayi/l10n/app_localizations.dart';
import 'package:changayi/models/observation.dart';
import 'package:changayi/share_card/rendering/share_card_view.dart';

/// Captures the open share sheet for design review.
/// SHARE_SHEET_PNG=/tmp/sheet.png flutter test test/share_card/share_sheet_preview_test.dart
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final loader = FontLoader('Chilanka')
      ..addFont(rootBundle.load('assets/fonts/Chilanka-Regular.ttf'));
    await loader.load();
  });

  testWidgets('sheet layout', (tester) async {
    const content = 'ചങ്ങായി,\n\n'
        'ഒരേ പാട്ട്\n'
        'വേറെ ദിവസങ്ങളിൽ\n'
        'വേറെ കഥ പറയും.';
    final obs = Observation(
      id: '2026-08-22',
      publishDate: '2026-08-22',
      content: content,
      category: 'notice',
      tags: const [],
      createdAt: DateTime(2026, 8, 22),
      updatedAt: DateTime(2026, 8, 22),
    );

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    late BuildContext capturedContext;
    final sheetKey = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            capturedContext = context;
            return Scaffold(
              body: SizedBox.shrink(),
            );
          },
        ),
        builder: (context, child) => RepaintBoundary(
          key: sheetKey,
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
    // ignore: unawaited_futures
    showShareSheet(context: capturedContext, observation: obs, seed: obs.date);
    // Advance the fake clock through the Lift animation…
    await tester.pumpAndSettle();
    // …then give the real event loop time for logo decode, and flush frames.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();
    await tester.pump();

    final outPath = Platform.environment['SHARE_SHEET_PNG'];
    if (outPath != null) {
      final boundary =
          sheetKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await tester.runAsync<ui.Image?>(
        () => boundary.toImage(),
      );
      final png = await tester.runAsync<ByteData?>(
        () => image!.toByteData(format: ui.ImageByteFormat.png),
      );
      File(outPath).writeAsBytesSync(png!.buffer.asUint8List());
    }
    expect(find.text('4:5'), findsOneWidget);
    expect(find.text('9:16'), findsOneWidget);
    // Preview + as many picker tiles as fit on a phone-width sheet
    // (ListView is lazy).
    expect(find.byType(ShareCardView), findsAtLeastNWidgets(5));
  });
}
