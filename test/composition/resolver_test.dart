import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:changayi/composition/resolver.dart';
import 'package:changayi/composition/resolved.dart';
import 'package:changayi/composition/vocabulary.dart';
import 'package:changayi/models/presentation.dart';

PresentationMetadata _meta({
  String family = 'balanced',
  String scale = 'medium',
  int variation = 0,
}) {
  return PresentationMetadata(
    version: 1,
    family: family,
    density: 'medium',
    scale: scale,
    alignment: 'left',
    position: 'center',
    lineSpacing: 'normal',
    accent: 'none',
    variation: variation,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('each family resolves', () {
    for (final family in CompositionFamily.values) {
      test('$family → valid ResolvedComposition', () {
        final result = resolvePresentation(
          malayalamText: 'ചങ്ങായി',
          meta: _meta(family: family.name),
          availableWidth: 560,
          availableHeight: 400,
          rendererType: RendererType.home,
        );
        expect(result.fontSize, greaterThan(0));
        expect(result.lineHeight, greaterThan(0));
        expect(result.maxWidth, greaterThan(0));
        expect(result.family, family);
      });
    }
  });

  group('determinism', () {
    test('same input returns identical result', () {
      final a = resolvePresentation(
        malayalamText: 'ചങ്ങായി',
        meta: _meta(),
        availableWidth: 560,
        availableHeight: 400,
        rendererType: RendererType.home,
      );
      final b = resolvePresentation(
        malayalamText: 'ചങ്ങായി',
        meta: _meta(),
        availableWidth: 560,
        availableHeight: 400,
        rendererType: RendererType.home,
      );
      expect(b.fontSize, a.fontSize);
      expect(b.lineHeight, a.lineHeight);
      expect(b.maxWidth, a.maxWidth);
      expect(b.alignment, a.alignment);
      expect(b.verticalPosition, a.verticalPosition);
      expect(b.accent, a.accent);
      expect(b.overflowAllowed, a.overflowAllowed);
    });
  });

  group('fallback', () {
    test('null metadata → balanced family', () {
      final result = resolvePresentation(
        malayalamText: 'ചങ്ങായി',
        meta: PresentationMetadata.fallback,
        availableWidth: 560,
        availableHeight: 400,
        rendererType: RendererType.home,
      );
      expect(result.family, CompositionFamily.balanced);
      expect(result.fontSize, greaterThan(0));
    });

    test('unknown family → balanced', () {
      final result = resolvePresentation(
        malayalamText: 'ചങ്ങായി',
        meta: _meta(family: 'nonexistent'),
        availableWidth: 560,
        availableHeight: 400,
        rendererType: RendererType.home,
      );
      expect(result.family, CompositionFamily.balanced);
    });

    test('unknown scale → medium', () {
      final resultMedium = resolvePresentation(
        malayalamText: 'ച',
        meta: _meta(scale: 'medium'),
        availableWidth: 560,
        availableHeight: 1000,
        rendererType: RendererType.home,
      );
      final resultUnknown = resolvePresentation(
        malayalamText: 'ച',
        meta: _meta(scale: 'unknownScale'),
        availableWidth: 560,
        availableHeight: 1000,
        rendererType: RendererType.home,
      );
      expect(resultUnknown.fontSize, resultMedium.fontSize);
    });
  });

  group('text measurement', () {
    test('single char → large font (fits available height)', () {
      final result = resolvePresentation(
        malayalamText: 'ച',
        meta: _meta(scale: 'large'),
        availableWidth: 560,
        availableHeight: 1000,
        rendererType: RendererType.home,
      );
      expect(result.fontSize, greaterThanOrEqualTo(28));
      expect(result.overflowAllowed, isFalse);
    });

    test('long Malayalam text → smaller font', () {
      final longText = 'ചങ്ങായി, ഇന്ന് രാവിലെ ജനലിലൂടെ പുറത്തേക്ക് '
          'നോക്കിയപ്പോൾ മഴ പതുക്കെ പെയ്യുന്നത് കണ്ടു. '
          'ആരും കാണുന്നില്ലെങ്കിലും മരങ്ങൾക്കും ഇലകൾക്കും '
          'മുകളിൽ അത് തുടർന്നു പെയ്തുകൊണ്ടിരുന്നു.';

      final resultLarge = resolvePresentation(
        malayalamText: longText,
        meta: _meta(scale: 'medium'),
        availableWidth: 560,
        availableHeight: 1000,
        rendererType: RendererType.home,
      );
      final resultCramped = resolvePresentation(
        malayalamText: longText,
        meta: _meta(scale: 'medium'),
        availableWidth: 560,
        availableHeight: 100,
        rendererType: RendererType.home,
      );
      expect(resultCramped.fontSize, lessThan(resultLarge.fontSize));
    });

    test('long unbroken Malayalam word respects maxWidth', () {
      const longWord = 'ചങ്ങായിചങ്ങായിചങ്ങായിചങ്ങായിചങ്ങായി';
      final result = resolvePresentation(
        malayalamText: longWord,
        meta: _meta(),
        availableWidth: 200,
        availableHeight: 400,
        rendererType: RendererType.home,
      );
      expect(result.maxWidth, lessThanOrEqualTo(200));
    });

    test('empty text → valid composition, no crash', () {
      final result = resolvePresentation(
        malayalamText: '',
        meta: _meta(),
        availableWidth: 560,
        availableHeight: 400,
        rendererType: RendererType.home,
      );
      expect(result.fontSize, greaterThan(0));
      expect(result.overflowAllowed, isFalse);
    });
  });

  group('variation', () {
    test('variation 0 and 3 produce distinct results', () {
      final v0 = resolvePresentation(
        malayalamText: 'ച',
        meta: _meta(variation: 0),
        availableWidth: 560,
        availableHeight: 1000,
        rendererType: RendererType.home,
      );
      final v3 = resolvePresentation(
        malayalamText: 'ച',
        meta: _meta(variation: 3),
        availableWidth: 560,
        availableHeight: 1000,
        rendererType: RendererType.home,
      );

      final someDiffer = v0.verticalPosition != v3.verticalPosition ||
          v0.margins != v3.margins ||
          v0.accentVariation != v3.accentVariation ||
          v0.paragraphSpacing != v3.paragraphSpacing;
      expect(someDiffer, isTrue,
          reason: 'variation 0 and 3 should produce at least one difference');
    });

    test('variations with same family produce similar font sizes', () {
      final v0 = resolvePresentation(
        malayalamText: 'ച',
        meta: _meta(variation: 0),
        availableWidth: 560,
        availableHeight: 1000,
        rendererType: RendererType.home,
      );
      final v1 = resolvePresentation(
        malayalamText: 'ച',
        meta: _meta(variation: 1),
        availableWidth: 560,
        availableHeight: 1000,
        rendererType: RendererType.home,
      );
      expect(v0.fontSize, v1.fontSize);
      expect(v0.family, v1.family);
    });
  });

  group('renderer type', () {
    test('share renderer always succeeds', () {
      final result = resolvePresentation(
        malayalamText: 'ചങ്ങായി ' * 200,
        meta: _meta(),
        availableWidth: 800,
        availableHeight: double.infinity,
        rendererType: RendererType.share,
      );
      expect(result.fontSize, greaterThanOrEqualTo(24));
      expect(result.overflowAllowed, isFalse);
    });

    test('home renderer with cramped space sets overflowAllowed', () {
      final result = resolvePresentation(
        malayalamText: 'ചങ്ങായി ' * 100,
        meta: _meta(),
        availableWidth: 560,
        availableHeight: 60,
        rendererType: RendererType.home,
      );
      expect(result.overflowAllowed, isTrue);
      expect(result.fontSize, 18.0);
      expect(result.lineHeight, lessThan(1.5));
    });
  });
}
