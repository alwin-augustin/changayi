import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:changayi/components/patterns/share_sheet.dart';
import 'package:changayi/l10n/app_localizations.dart';
import 'package:changayi/models/observation.dart';

/// Accessibility contract of the share-sheet picker (issue #32):
/// - every style tile speaks one compact node (role + state + Malayalam
///   name), never the whole observation previewed inside it;
/// - format/surface toggles expose selected state, carry a button role,
///   and meet the 44px touch minimum;
/// - no raw enum identifier ever surfaces as spoken or visible text;
/// - the expanded toggle target actually taps through.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final loader = FontLoader('Chilanka')
      ..addFont(rootBundle.load('assets/fonts/Chilanka-Regular.ttf'));
    await loader.load();
  });

  const styleNames = ['താൾ', 'ശാന്തം', 'കുറിപ്പ്', 'ഇടവേള', 'ഒഴുക്ക്', 'ഓർമ്മ'];
  const previewLine = 'ഒരേ പാട്ട്';

  Future<void> pumpSheet(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    const content = 'ചങ്ങായി,\n\n$previewLine\n'
        'വേറെ ദിവസങ്ങളിൽ\n'
        'വേറെ കഥ പറയും.';
    final o = Observation(
      id: '2026-08-22',
      publishDate: '2026-08-22',
      content: content,
      category: 'notice',
      tags: const [],
      createdAt: DateTime(2026, 8, 22),
      updatedAt: DateTime(2026, 8, 22),
    );

    late BuildContext capturedContext;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            capturedContext = context;
            return const Scaffold(body: SizedBox.shrink());
          },
        ),
      ),
    );
    // ignore: unawaited_futures
    showShareSheet(context: capturedContext, observation: o, seed: o.date);
    await tester.pumpAndSettle();
  }

  Iterable<Semantics> styleTileNodes(WidgetTester tester) =>
      tester.widgetList<Semantics>(find.byType(Semantics)).where(
            (s) =>
                s.properties.button == true &&
                (s.properties.label?.startsWith('ശൈലി:') ?? false),
          );

  Set<String> announcedStyleNames(WidgetTester tester) => {
        for (final node in styleTileNodes(tester))
          for (final name in styleNames)
            if (node.properties.label!.endsWith(name)) name,
      };

  testWidgets('style tiles speak one compact node each', (tester) async {
    await pumpSheet(tester);

    // All six tiles render at once in a fixed row — every name must be
    // announced.
    final seen = announcedStyleNames(tester);
    expect(seen, containsAll(styleNames.toSet()));

    // Every tile node stays compact: role + state + name only — the live
    // preview's text must never ride along in the label.
    for (final node in styleTileNodes(tester)) {
      expect(node.properties.selected, isNotNull,
          reason: '${node.properties.label} must expose selection state');
      expect(node.properties.label!.contains(previewLine), isFalse,
          reason: '${node.properties.label} leaks the previewed observation');
    }
  });

  Finder toggleWrapper(WidgetTester tester, String label) =>
      find.ancestor(
        of: find.text(label),
        matching: find.byWidgetPredicate(
          (w) =>
              w is GestureDetector &&
              w.behavior == HitTestBehavior.opaque &&
              w.child is Padding,
        ),
      ).first;

  testWidgets(
      'toggles expose state + button role and meet the 44px touch minimum',
      (tester) async {
    await pumpSheet(tester);

    for (final label in ['4:5', '9:16', 'വെളിച്ചം', 'ഇരുട്ട്']) {
      final wrapper = toggleWrapper(tester, label);
      expect(wrapper, findsOneWidget, reason: label);

      final box = tester.renderObject<RenderBox>(wrapper);
      expect(box.size.width, greaterThanOrEqualTo(44.0),
          reason: '$label touch width');
      expect(box.size.height, greaterThanOrEqualTo(44.0),
          reason: '$label touch height');

      final semantics = tester.widgetList<Semantics>(
        find.ancestor(of: find.text(label), matching: find.byType(Semantics)),
      ).where((s) => s.properties.selected != null).toList();
      expect(semantics, isNotEmpty, reason: '$label must expose its state');
      expect(semantics.first.properties.button, isTrue,
          reason: '$label must speak as a button');
    }
  });

  testWidgets('a plain center tap flips selection', (tester) async {
    // Regression: the chip used to delegate its visuals to an inner
    // AppButton whose own gesture detector won the arena even when
    // disabled — center taps died in the padding ring only.
    await pumpSheet(tester);

    bool darkSelected() {
      final nodes = tester.widgetList<Semantics>(
        find.ancestor(
            of: find.text('ഇരുട്ട്'), matching: find.byType(Semantics)),
      ).where((s) => s.properties.selected != null).toList();
      return nodes.first.properties.selected!;
    }

    expect(darkSelected(), isFalse);
    await tester.tap(find.text('ഇരുട്ട്'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(darkSelected(), isTrue,
        reason: 'center of the chip must be tappable');

    bool nine16Selected() {
      final nodes = tester.widgetList<Semantics>(
        find.ancestor(of: find.text('9:16'), matching: find.byType(Semantics)),
      ).where((s) => s.properties.selected != null).toList();
      return nodes.first.properties.selected!;
    }

    expect(nine16Selected(), isFalse);
    await tester.tap(find.text('9:16'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(nine16Selected(), isTrue);
  });

  testWidgets('expanded target taps through and flips selection',
      (tester) async {
    await pumpSheet(tester);

    bool nine16Selected() {
      final nodes = tester.widgetList<Semantics>(
        find.ancestor(of: find.text('9:16'), matching: find.byType(Semantics)),
      ).where((s) => s.properties.selected != null).toList();
      return nodes.first.properties.selected!;
    }

    expect(nine16Selected(), isFalse);

    // Tap the far corner of the *padded* target — outside the 32px visual
    // chip, inside the accessibility-expanded area.
    final box = tester.renderObject<RenderBox>(toggleWrapper(tester, '9:16'));
    final corner = box.localToGlobal(
      Offset(box.size.width - 2.0, box.size.height - 2.0),
    );
    await tester.tapAt(corner);
    await tester.pumpAndSettle();

    expect(nine16Selected(), isTrue,
        reason: 'padding area of the toggle must be tappable');
  });

  testWidgets('no raw enum identifiers surface anywhere', (tester) async {
    await pumpSheet(tester);

    const identifiers = [
      'shantham', 'thaal', 'kurippu', 'idavela', 'ozhukku', 'ormma',
      'portrait4x5', 'story9x16', 'light', 'dark',
    ];
    for (final id in identifiers) {
      expect(find.textContaining(id, findRichText: true), findsNothing,
          reason: '"$id" leaked into visible UI');
      for (final node in tester.widgetList<Semantics>(
        find.byType(Semantics),
      )) {
        final label = node.properties.label ?? '';
        expect(label.contains(id), isFalse,
            reason: '"$id" leaked into a semantics label: $label');
      }
    }
  });
}
