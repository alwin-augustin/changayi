import 'dart:collection';

import '../models/note.dart';
import '../models/saved_stone.dart';
import 'time_index_model.dart';

/// Groups resident entries into the immutable Time Index projection.
///
/// Entries carry UTC timestamps (the DB stores ISO-8601 UTC text); days are
/// bucketed in **local** time so the index always agrees with how dates are
/// shown on cards (`formatMlDate(note.createdAt)`). Grouping runs over id +
/// date only — bodies never pass through here.
class TimeIndexBuilder {
  const TimeIndexBuilder._();

  static List<TimeIndexYear> fromNotes(List<Note> notes) {
    return _build([
      for (final note in notes) (date: note.createdAt, id: note.id),
    ]);
  }

  static List<TimeIndexYear> fromStones(
    List<SavedStoneWithObservation> stones,
  ) {
    return _build([
      for (final stone in stones) (date: stone.savedAt, id: stone.id),
    ]);
  }

  /// The single grouping path shared by Notes and Kallukal.
  ///
  /// Accepts entries in any order; output is strictly newest → oldest at
  /// every level. Empty years/months/days cannot exist by construction.
  static List<TimeIndexYear> _build(List<({DateTime date, String id})> entries) {
    if (entries.isEmpty) return const [];

    final sorted = List.of(entries)
      ..sort((a, b) => b.date.compareTo(a.date));

    final years = SplayTreeMap<int, Map<int, Map<DateTime, List<String>>>>(
      (a, b) => b.compareTo(a),
    );

    for (final entry in sorted) {
      final local = entry.date.toLocal();
      final day = DateTime(local.year, local.month, local.day);
      final daysForMonth = years
          .putIfAbsent(local.year, () => SplayTreeMap((a, b) => b.compareTo(a)))
          .putIfAbsent(local.month, () => {})
          .putIfAbsent(day, () => <String>[]);

      // Newest first within a day: `sorted` is already desc, and identical
      // timestamps keep their input order via stable list append.
      daysForMonth.add(entry.id);
    }

    return [
      for (final yearEntry in years.entries)
        TimeIndexYear(
          year: yearEntry.key,
          months: [
            for (final monthEntry in yearEntry.value.entries)
              TimeIndexMonth(
                month: monthEntry.key,
                days: [
                  for (final dayEntry in monthEntry.value.entries)
                    TimeIndexDay(date: dayEntry.key, entryIds: dayEntry.value),
                ],
              ),
          ],
        ),
    ];
  }
}
