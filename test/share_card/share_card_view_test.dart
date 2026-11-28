import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:changayi/composition/motifs.dart';
import 'package:changayi/models/observation.dart';
import 'package:changayi/share_card/domain/share_card_format.dart';
import 'package:changayi/share_card/domain/share_card_style.dart';
import 'package:changayi/share_card/rendering/share_card_view.dart';
import 'package:changayi/share_card/rendering/text_fitter.dart';
import 'package:changayi/share_card/styles/share_card_styles.dart';

Observation _obs(String content, {List<String> tags = const []}) => Observation(
      id: '2026-08-22',
      publishDate: '2026-08-22',
      content: content,
      category: 'notice',
      tags: tags,
      createdAt: DateTime(2026, 8, 22),
      updatedAt: DateTime(2026, 8, 22),
    );

Future<ui.Image> _capture(
  WidgetTester tester,
  ShareCardView card,
) async {
  final key = GlobalKey();
  // The card is laid out in output pixels; give the test surface room so
  // nothing clamps it (the app's overlay mount never does).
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
  // finish decoding, then flush the frame it schedules. Otherwise the
  // capture races the decoder and pixels vary run to run.
  // (runAsync calls must stay sequential, never nested.)
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 200)),
  );
  await tester.pump();
  await tester.pump();
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image =
      await tester.runAsync<ui.Image?>(() => boundary.toImage());
  return image ??
      (throw StateError('RepaintBoundary capture produced no image'));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final loader = FontLoader('Chilanka')
      ..addFont(rootBundle.load('assets/fonts/Chilanka-Regular.ttf'));
    await loader.load();
  });

  const content = 'ചങ്ങായി,\n\n'
      'ഒരേ പാട്ട്\n'
      'വേറെ ദിവസങ്ങളിൽ\n'
      'വേറെ കഥ പറയും.';

  testWidgets('renders exact 4:5 canvas', (tester) async {
    final image = await _capture(
      tester,
      ShareCardView(
        observation: _obs(content),
        style: ShareCardStyle.thaal,
        format: ShareCardFormat.portrait4x5,
        surface: ShareCardSurface.light,
      ),
    );
    expect(image.width, 1080);
    expect(image.height, 1350);
    image.dispose();
  });

  testWidgets('renders exact 9:16 canvas', (tester) async {
    final image = await _capture(
      tester,
      ShareCardView(
        observation: _obs(content),
        style: ShareCardStyle.thaal,
        format: ShareCardFormat.story9x16,
        surface: ShareCardSurface.dark,
      ),
    );
    expect(image.width, 1080);
    expect(image.height, 1920);
    image.dispose();
  });

  // Captured separately so only one large image lives at a time —
  // double-capturing inside one test deadlocks the tester isolate.
  ByteData? determinismA;

  testWidgets('determinism: first capture', (tester) async {
    final image = await _capture(
      tester,
      ShareCardView(observation: _obs(content)),
    );
    determinismA = await tester.runAsync<ByteData?>(
      () => image.toByteData(format: ui.ImageByteFormat.png),
    );
    image.dispose();
    expect(determinismA, isNotNull);
  });

  testWidgets('determinism: second capture is identical', (tester) async {
    final image = await _capture(
      tester,
      ShareCardView(observation: _obs(content)),
    );
    final b = await tester.runAsync<ByteData?>(
      () => image.toByteData(format: ui.ImageByteFormat.png),
    );
    image.dispose();

    final aBytes = determinismA!.buffer.asUint8List();
    final bBytes = b!.buffer.asUint8List();
    var identical = aBytes.length == bBytes.length;
    var diffs = 0;
    for (var i = 0; i < aBytes.length && i < bBytes.length; i++) {
      if (aBytes[i] != bBytes[i]) {
        diffs++;
        identical = false;
      }
    }
    if (!identical) {
      // ignore: avoid_print
      print('PNG length a=${aBytes.length} b=${bBytes.length} '
          'differingBytes=$diffs');
    }
    expect(identical, isTrue);
  });

  testWidgets('all six styles compose in both formats', (tester) async {
    for (final style in ShareCardStyle.pickerOrder) {
      for (final format in ShareCardFormat.values) {
        final image = await _capture(
          tester,
          ShareCardView(
            observation: _obs(content),
            style: style,
            format: format,
          ),
        );
        expect(image.width, format.pixelWidth);
        expect(image.height, format.pixelHeight);
        image.dispose();
      }
    }
  });

  testWidgets('renders motif on ShareCardView when vertical whitespace allows',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 2200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: SingleChildScrollView(
          child: Center(
            child: ShareCardView(
              observation: _obs(
                'മഴ തോർന്നാലുടനെ\n\nഉറുമ്പുകൾ വീണ്ടും\n\nവരി കെട്ടിത്തുടങ്ങും.',
                tags: const ['ants', 'rain', 'continuity'],
              ),
              style: ShareCardStyle.thaal,
              format: ShareCardFormat.portrait4x5,
              surface: ShareCardSurface.light,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(ObservationMotifWidget), findsOneWidget);
  });

  testWidgets('omits motif when content crowds footer safe area',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 2200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final dense = List.filled(
      20,
      'നീണ്ട നിരീക്ഷണം പലവരികളിലേക്ക് ഒഴുകി പോകുന്നു.',
    ).join('\n');
    final fitted = fitShareCard(
      content: dense,
      spec: specFor(ShareCardStyle.thaal),
      format: ShareCardFormat.portrait4x5,
    );
    expect(fitted.overflowed, isFalse);
    expect(fitted.spaceBelow, lessThan(200.0));

    await tester.pumpWidget(
      MaterialApp(
        home: SingleChildScrollView(
          child: Center(
            child: ShareCardView(
              observation: _obs(dense, tags: const ['ants']),
              style: ShareCardStyle.thaal,
              format: ShareCardFormat.portrait4x5,
              surface: ShareCardSurface.light,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(ObservationMotifWidget), findsNothing);
  });
}
