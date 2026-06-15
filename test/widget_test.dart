// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:aliya/main.dart';

void main() {
  testWidgets('Aliya app renders daily wisdom screen successfully', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const AliyaApp());

    // Verify that our monogram "അ" is displayed.
    expect(find.text('അ'), findsOneWidget);

    // Verify that the bottom navigation bar labels exist.
    expect(find.text('ഇന്ന്'), findsOneWidget);
    expect(find.text('കല്ലുകൾ'), findsOneWidget);
  });
}
