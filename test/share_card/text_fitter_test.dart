import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:changayi/share_card/domain/share_card_format.dart';
import 'package:changayi/share_card/domain/share_card_spec.dart';
import 'package:changayi/share_card/rendering/observation_layout.dart';
import 'package:changayi/share_card/rendering/text_fitter.dart';

/// A fixed reference spec so band/floor behavior is asserted against
/// known numbers rather than a style still being tuned.
const _spec = ShareCardSpec(
  lightPaper: Color(0xFFF8F4ED),
  lightInk: Color(0xFF211D17),
  hMargin: 0.11,
  topMargin: 0.09,
  footerSafeArea: 0.08,
  alignment: TextAlign.left,
  verticalPosition: 0.40,
  greetingGapScale: 1.6,
  pauseGapScale: 0.90,
  minPauseGapScale: 0.30,
  lineHeight: 1.50,
  lineHeightMin: 1.35,
  bands: FontSizeBands(
    short: TypeBand(78, 64),
    medium: TypeBand(66, 54),
    long: TypeBand(54, 46),
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final loader = FontLoader('Chilanka')
      ..addFont(rootBundle.load('assets/fonts/Chilanka-Regular.ttf'));
    await loader.load();
  });

  group('EditorialLayout.parse', () {
    test('keeps breaks inside groups and pauses between groups', () {
      final layout = EditorialLayout.parse('ഒരേ പാട്ട്\nവേറെ കഥ\n\nരണ്ടാമത്തെ ഭാഗം');
      expect(layout.groups, hasLength(2));
      expect(layout.groups.first.lines, ['ഒരേ പാട്ട്', 'വേറെ കഥ']);
      expect(layout.groups.last.lines, ['രണ്ടാമത്തെ ഭാഗം']);
    });

    test('multiple blank lines never stack boundaries', () {
      final layout = EditorialLayout.parse('ഒന്ന്\n\n\n\nരണ്ട്');
      expect(layout.groups, hasLength(2));
    });

    test('detects the greeting salutation', () {
      final layout = EditorialLayout.parse('ചങ്ങായി,\n\nചായ തണുത്തു.');
      expect(layout.opensWithGreeting, isTrue);
    });

    test('content without a greeting renders as-is', () {
      final layout = EditorialLayout.parse('ചായ തണുത്തു.');
      expect(layout.opensWithGreeting, isFalse);
    });

    test('whitespace-only content produces an empty layout', () {
      expect(EditorialLayout.parse('  \n\n ').isEmpty, isTrue);
    });
  });

  group('fitShareCard', () {
    const format = ShareCardFormat.portrait4x5;

    test('short content keeps its preferred size', () {
      final fitted = fitShareCard(
        content: 'ചങ്ങായി,\n\nചായയിലെ മധുരം.',
        spec: _spec,
        format: format,
      );
      expect(fitted.fontSize, _spec.bands.short.preferred);
      expect(fitted.lineHeight, _spec.lineHeight);
      expect(fitted.overflowed, isFalse);
    });

    test('long content starts from the long band', () {
      final longText =
          'ചങ്ങായി,\n\n${List.filled(12, 'നീണ്ട നിരീക്ഷണം പലവരികളിലേക്ക്').join('\n')}';
      final fitted = fitShareCard(
        content: longText,
        spec: _spec,
        format: format,
      );
      expect(fitted.fontSize, lessThanOrEqualTo(_spec.bands.long.preferred));
      expect(fitted.fontSize, greaterThanOrEqualTo(_spec.bands.long.min));
      expect(fitted.overflowed, isFalse);
    });

    test('greeting gets more room than ordinary pauses', () {
      final layout = EditorialLayout.parse('ചങ്ങായി,\n\nഒന്ന്\n\nരണ്ട്');
      expect(layout.groups, hasLength(3));

      final fitted = fitShareCard(
        content: 'ചങ്ങായി,\n\nഒന്ന്\n\nരണ്ട്',
        spec: _spec,
        format: format,
      );
      expect(fitted.gaps, hasLength(2));
      expect(fitted.gaps.first, greaterThan(fitted.gaps.last));
    });

    test('is deterministic', () {
      const content = 'ചങ്ങായി,\n\nഒരേ പാട്ട്\nവേറെ ദിവസങ്ങളിൽ\nവേറെ കഥ പറയും.';
      final a = fitShareCard(content: content, spec: _spec, format: format);
      final b = fitShareCard(content: content, spec: _spec, format: format);
      expect(a.fontSize, b.fontSize);
      expect(a.lineHeight, b.lineHeight);
      expect(a.blockTop, b.blockTop);
      expect(a.gaps, b.gaps);
      expect(a.columnWidth, b.columnWidth);
    });

    test('empty content yields a valid card frame', () {
      final fitted = fitShareCard(content: '   ', spec: _spec, format: format);
      expect(fitted.overflowed, isFalse);
      expect(fitted.gaps, isEmpty);
      expect(fitted.blockTop, closeTo(_spec.topMargin.pxOf(format.height), 0.5));
    });

    test('content zone respects footer safe area', () {
      final fitted = fitShareCard(
        content:
            'ചങ്ങായി,\n\n${List.filled(20, 'അടിയിലേക്ക് നീളുന്ന വരികൾ').join('\n')}',
        spec: _spec,
        format: format,
      );

      final zoneBottom = format.height * (1 - _spec.footerSafeArea);
      // Recompute what the fitter saw, using the same public measurement
      // path, and confirm the block ends above the footer strip.
      final layout = EditorialLayout.parse(
        'ചങ്ങായി,\n\n${List.filled(20, 'അടിയിലേക്ക് നീളുന്ന വരികൾ').join('\n')}',
      );
      var total = 0.0;
      for (final g in layout.groups) {
        final tp = TextPainter(
          text: TextSpan(
            text: g.text,
            style: TextStyle(
              fontFamily: 'Chilanka',
              fontSize: fitted.fontSize,
              height: fitted.lineHeight,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: fitted.columnWidth);
        total += tp.height;
        tp.dispose();
      }
      for (final g in fitted.gaps) {
        total += g;
      }

      expect(fitted.overflowed, isFalse);
      expect(fitted.blockTop + total, lessThanOrEqualTo(zoneBottom + 0.5));
    });

    test('an unbreakable Malayalam word wraps inside the column', () {
      const word = 'കണ്ടില്ലെന്നുപോകുന്നിടത്തുനിന്നും';
      final fitted = fitShareCard(
        content: word * 6,
        spec: _spec,
        format: format,
      );
      final tp = TextPainter(
        text: TextSpan(
          text: word * 6,
          style: TextStyle(
            fontFamily: 'Chilanka',
            fontSize: fitted.fontSize,
            height: fitted.lineHeight,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: fitted.columnWidth);
      expect(tp.height, greaterThan(fitted.fontSize * fitted.lineHeight));
      tp.dispose();
      expect(fitted.overflowed, isFalse);
    });

    test('never drops below the absolute floor even when pathological', () {
      final wall = List.filled(80, 'നിരത്തിനിരത്തിനിര').join();
      final fitted = fitShareCard(content: wall, spec: _spec, format: format);
      expect(fitted.fontSize, greaterThanOrEqualTo(34.0));
    });
  });
}
