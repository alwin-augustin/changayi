import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:changayi/components/core/changayi_logo.dart';
import 'package:changayi/theme/tokens.dart';
import 'package:changayi/theme/theme_controller.dart';

void main() {
  Future<void> pumpLogo(
    WidgetTester tester, {
    double size = 24.0,
    ChangayiLogoColor color = ChangayiLogoColor.green,
    String? semanticLabel,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          extensions: const [AppThemeExtension.paper],
        ),
        home: Scaffold(
          body: Center(
            child: ChangayiLogo(
              size: size,
              color: color,
              semanticLabel: semanticLabel,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('renders at the full size ladder without overflow', (tester) async {
    for (final size in [16.0, 20.0, 24.0, 32.0, 48.0, 56.0, 64.0, 96.0]) {
      await tester.binding.setSurfaceSize(Size(size * 2 + 40, size * 2 + 40));
      await pumpLogo(tester, size: size);
      expect(tester.takeException(), isNull);
      final imageFinder = find.byType(Image);
      expect(imageFinder, findsOneWidget);
      final renderedSize = tester.getSize(imageFinder);
      expect(renderedSize.width, size);
      expect(renderedSize.height, size);
    }
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('green variant loads the green master untinted', (tester) async {
    await pumpLogo(tester, color: ChangayiLogoColor.green);
    final image = tester.widget<Image>(find.byType(Image));
    expect(image.image, isA<AssetImage>());
    expect((image.image as AssetImage).assetName,
        'assets/logo/changayi_logo_green.png');
    expect(image.color, isNull);
    expect(image.colorBlendMode, isNull);
  });

  testWidgets('charcoal variant loads the charcoal master untinted',
      (tester) async {
    await pumpLogo(tester, color: ChangayiLogoColor.charcoal);
    final image = tester.widget<Image>(find.byType(Image));
    expect((image.image as AssetImage).assetName,
        'assets/logo/changayi_logo_charcoal.png');
    expect(image.color, isNull);
  });

  testWidgets('light variant re-inks the charcoal master via srcIn',
      (tester) async {
    await pumpLogo(tester, color: ChangayiLogoColor.light);
    final image = tester.widget<Image>(find.byType(Image));
    expect((image.image as AssetImage).assetName,
        'assets/logo/changayi_logo_charcoal.png');
    expect(image.colorBlendMode, BlendMode.srcIn);
    expect(image.color, isNotNull);
  });

  testWidgets('decorative by default: no semantics node', (tester) async {
    await pumpLogo(tester);
    expect(find.bySemanticsLabel('ചങ്ങായി'), findsNothing);
  });

  testWidgets('semantic label exposes ചങ്ങായി when provided', (tester) async {
    await pumpLogo(tester, semanticLabel: 'ചങ്ങായി');
    expect(find.bySemanticsLabel('ചങ്ങായി'), findsOneWidget);
  });

  testWidgets('variantFor picks green on paper, light on charcoal surfaces',
      (tester) async {
    ChangayiLogoColor? paperVariant;
    ChangayiLogoColor? charcoalVariant;

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('paper'),
        theme: ThemeController().themeData,
        home: Builder(
          builder: (context) {
            paperVariant = ChangayiLogo.variantFor(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(paperVariant, ChangayiLogoColor.green);

    final charcoal = ThemeController();
    await charcoal.setThemeMode(AppThemeMode.charcoal);
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('charcoal'),
        theme: charcoal.themeData,
        home: Builder(
          builder: (context) {
            charcoalVariant = ChangayiLogo.variantFor(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(charcoalVariant, ChangayiLogoColor.light);
  });
}
