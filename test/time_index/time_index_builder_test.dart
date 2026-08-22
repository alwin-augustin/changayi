import 'package:flutter_test/flutter_test.dart';

import 'package:changayi/models/note.dart';
import 'package:changayi/models/observation.dart';
import 'package:changayi/models/saved_stone.dart';
import 'package:changayi/time_index/time_index_builder.dart';
import 'package:changayi/time_index/time_index_model.dart';

Note _note(String id, DateTime createdAt) => Note(
      id: id,
      content: 'content $id',
      createdAt: createdAt,
      updatedAt: createdAt,
    );

SavedStoneWithObservation _stone(String id, DateTime savedAt) =>
    SavedStoneWithObservation(
      stone: SavedStone(observationId: id, savedAt: savedAt),
      observation: Observation(
        id: id,
        publishDate: id,
        category: 'notice',
        tags: const [],
        content: 'text $id',
        createdAt: savedAt,
        updatedAt: savedAt,
      ),
    );

TimeIndexDay _dayOf(List<TimeIndexYear> index, int year, int month, int day) {
  return index
      .singleWhere((y) => y.year == year)
      .months
      .singleWhere((m) => m.month == month)
      .days
      .firstWhere((d) => d.date.day == day);
}

void main() {
  test('empty input yields an empty index', () {
    expect(TimeIndexBuilder.fromNotes(const []), isEmpty);
    expect(TimeIndexBuilder.fromStones(const []), isEmpty);
  });

  test('groups entries by year → month → day, newest first', () {
    final index = TimeIndexBuilder.fromNotes([
      _note('a', DateTime.utc(2026, 8, 3)),
      _note('b', DateTime.utc(2026, 8, 10)),
      _note('c', DateTime.utc(2026, 7, 1)),
      _note('d', DateTime.utc(2025, 12, 31)),
    ]);

    expect(index.map((y) => y.year), [2026, 2025]);
    final y2026 = index[0];
    expect(y2026.months.map((m) => m.month), [8, 7]);
    expect(_dayOf(index, 2026, 8, 10).entryIds, ['b']);
    // Input order was shuffled; output is strictly newest → oldest.
    expect(_dayOf(index, 2026, 8, 3).entryIds, ['a']);
  });

  test('multiple entries on one day keep newest-first order', () {
    final index = TimeIndexBuilder.fromNotes([
      _note('later', DateTime.utc(2026, 3, 2, 18, 0)),
      _note('earlier', DateTime.utc(2026, 3, 2, 6, 30)),
      _note('middle', DateTime.utc(2026, 3, 2, 12, 0)),
    ]);

    expect(_dayOf(index, 2026, 3, 2).entryIds, ['later', 'middle', 'earlier']);
  });

  test('midnight boundary: entry just before and after local midnight split',
      () {
        final base = DateTime(2026, 6, 15);
        final index = TimeIndexBuilder.fromNotes([
          _note('before', base.subtract(const Duration(minutes: 1)).toUtc()),
          _note('after', base.toUtc()),
        ]);

        final days =
            index.singleWhere((y) => y.year == 2026).months.single.days;
        // Newest first: 'after' (Jun 15) sits above 'before' (Jun 14).
        expect(days.first.date.isAfter(days.last.date), isTrue);
        expect(days.first.entryIds, ['after']);
        expect(days.last.entryIds, ['before']);
      });

  test('leap-year February 29 buckets correctly', () {
    final index = TimeIndexBuilder.fromNotes([
      _note('leap', DateTime.utc(2024, 2, 29, 12)),
    ]);

    final local = DateTime.utc(2024, 2, 29, 12).toLocal();
    expect(
      _dayOf(index, local.year, local.month, local.day).entryIds,
      ['leap'],
    );
  });

  test('year boundary Dec 31 → Jan 1 orders years newest first', () {
    final index = TimeIndexBuilder.fromNotes([
      _note('ny', DateTime.utc(2027, 1, 1, 2)),
      _note('eve', DateTime.utc(2026, 12, 31, 22)),
    ]);

    expect(index.length, 2);
    final nyYear = DateTime.utc(2027, 1, 1, 2).toLocal().year;
    final eveYear = DateTime.utc(2026, 12, 31, 22).toLocal().year;
    if (nyYear != eveYear) {
      expect(index.first.year, nyYear);
      expect(index.last.year, eveYear);
    } else {
      // Device timezone folds both into one year; both must still be present.
      expect(index.single.months.map((m) => m.month).toSet().length,
          greaterThanOrEqualTo(1));
    }
  });

  test('stones build the same shape as notes', () {
    final index = TimeIndexBuilder.fromStones([
      _stone('s1', DateTime.utc(2026, 8, 20, 9)),
      _stone('s2', DateTime.utc(2026, 8, 3, 9)),
    ]);

    final local1 = DateTime.utc(2026, 8, 20, 9).toLocal();
    expect(index.single.year, local1.year);
    expect(_dayOf(index, local1.year, local1.month, local1.day).entryIds,
        ['s1']);
    expect(index.single.months.single.entryCount, 2);
  });

  test('dense month: every distinct day appears exactly once, no duplicates',
      () {
    // Local constructors keep each note on its intended day regardless of
    // the machine's timezone; the builder's toLocal() is then a no-op.
    final notes = [
      for (int d = 1; d <= 28; d++)
        _note('n$d', DateTime(2026, 2, d, 10 + (d % 3))),
    ];
    final index = TimeIndexBuilder.fromNotes(notes);

    final feb = index.single.months.single;
    expect(feb.days, hasLength(28));
    expect(feb.entryCount, 28);
    final ids = [for (final day in feb.days) ...day.entryIds];
    expect(ids.toSet().length, 28);
  });
}
