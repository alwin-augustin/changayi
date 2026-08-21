import 'package:drift/drift.dart';

import '../database.dart';
import '../tables.dart';

part 'observation_dao.g.dart';

@DriftAccessor(tables: [Observations])
class ObservationDao extends DatabaseAccessor<AppDatabase>
    with _$ObservationDaoMixin {
  ObservationDao(super.db);

  Future<List<ObservationRow>> getAll() {
    return (select(
      observations,
    )..orderBy([(t) => OrderingTerm.asc(t.publishDate)])).get();
  }

  Future<int> count() async {
    final c = countAll();
    final row = await (selectOnly(observations)..addColumns([c])).getSingle();
    return row.read(c) ?? 0;
  }

  Future<ObservationRow?> getById(String id) {
    return (select(
      observations,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  /// Insert or update a batch of observations from the remote content feed.
  ///
  /// Unlike the asset import (insertOrIgnore), conflicts overwrite content,
  /// category, tags and updatedAt — this is what lets remote edits propagate.
  /// createdAt is deliberately excluded from the update so the first-seen
  /// date of an observation survives later edits.
  Future<void> upsertAll(List<ObservationsCompanion> rows) {
    return batch((b) {
      for (final row in rows) {
        b.insert(
          observations,
          row,
          onConflict: DoUpdate(
            (_) => ObservationsCompanion(
              publishDate: row.publishDate,
              content: row.content,
              category: row.category,
              tags: row.tags,
              presentation: row.presentation,
              updatedAt: row.updatedAt,
            ),
          ),
        );
      }
    });
  }
}
