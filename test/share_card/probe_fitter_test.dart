import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:changayi/share_card/domain/share_card_format.dart';
import 'package:changayi/share_card/domain/share_card_style.dart';
import 'package:changayi/share_card/styles/share_card_styles.dart';
import 'package:changayi/share_card/rendering/text_fitter.dart';
import 'package:changayi/share_card/rendering/observation_layout.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final loader = FontLoader('Chilanka')
      ..addFont(rootBundle.load('assets/fonts/Chilanka-Regular.ttf'));
    await loader.load();
  });

  test('probe fitter timing on all observations', () async {
    final entries =
        jsonDecode(await rootBundle.loadString('assets/content.json')) as List;
    // ignore: avoid_print
    print('content.json loaded: ${entries.length} entries');
    final sw = Stopwatch()..start();
    for (final e in entries) {
      final entry = e as Map<String, dynamic>;
      final content = entry['content'] as String;
      sw.reset();
      final fitted = fitShareCard(
        content: content,
        spec: specFor(ShareCardStyle.thaal),
        format: ShareCardFormat.portrait4x5,
      );
      final layout = EditorialLayout.parse(content);
      if (sw.elapsedMilliseconds > 50 || fitted.overflowed) {
        // ignore: avoid_print
        print('SLOW/OVER ${entry['date']}: ${sw.elapsedMilliseconds}ms '
            'fs=${fitted.fontSize} overflow=${fitted.overflowed} '
            'groups=${layout.groups.length}');
      }
    }
    // ignore: avoid_print
    print('all fits done in ${sw.elapsedMilliseconds}ms total-ish');
  });
}
