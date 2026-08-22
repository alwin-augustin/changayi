import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:changayi/theme/tokens.dart';
import 'package:changayi/time_index/time_index_mode.dart';
import 'package:changayi/time_index/time_index_model.dart';
import 'package:changayi/time_index/widgets/day_trail_view.dart';
import 'package:changayi/time_index/widgets/time_index_panel.dart';
import 'package:changayi/time_index/widgets/year_index_view.dart';

TimeIndexYear _year(int year, List<(int, int, String)> entries) {
  // entries: (month, day, id), assumed pre-grouped.
  final months = <int, Map<int, List<String>>>{};
  for (final (m, d, id) in entries) {
    months.putIfAbsent(m, () => {}).putIfAbsent(d, () => []).add(id);
  }
  return TimeIndexYear(
    year: year,
    months: [
      for (final e in months.entries)
        TimeIndexMonth(
          month: e.key,
          days: [
            for (final d in e.value.entries)
              TimeIndexDay(date: DateTime(year, e.key, d.key), entryIds: d.value),
          ],
        ),
    ],
  );
}

Widget _host(Widget child) {
  return MaterialApp(
    theme: ThemeData(
      useMaterial3: true,
      extensions: [AppThemeExtension.paper],
      scaffoldBackgroundColor: AppThemeExtension.paper.bg,
    ),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  testWidgets('panel opens on the year index and walks to the day trail',
      (tester) async {
    final years = [
      _year(2026, [(8, 20, 'n1'), (8, 3, 'n2'), (6, 12, 'n3')]),
      _year(2025, [(1, 9, 'n4')]),
    ];
    String? selected;
    bool closed = false;

    await tester.pumpWidget(_host(TimeIndexPanel(
      years: years,
      mode: TimeIndexMode.notes,
      previewFor: (id) => 'preview of $id',
      onDaySelected: (day) => selected = day.entryIds.first,
      onClose: () => closed = true,
    )));
    await tester.pumpAndSettle();

    // Year index: both years visible, months as dot clusters.
    expect(find.byType(YearIndexView), findsOneWidget);
    expect(find.text('2026'), findsOneWidget);
    expect(find.text('2025'), findsOneWidget);
    expect(find.byType(DayTrailView), findsNothing);

    // Select ഓഗസ്റ്റ് (August) → day trail replaces the year index.
    await tester.tap(find.text('ഓഗസ്റ്റ്').first);
    await tester.pumpAndSettle();
    expect(find.byType(DayTrailView), findsOneWidget);
    expect(find.text('preview of n1'), findsOneWidget);

    // Selecting a day hands the reference back; no detail UI is invented.
    await tester.tap(find.text('preview of n2'));
    await tester.pumpAndSettle();
    expect(selected, 'n2');
    expect(closed, isFalse);
  });
}
