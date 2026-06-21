import 'package:drift/drift.dart';

import '../database.dart';
import '../tables.dart';

part 'observation_dao.g.dart';

@DriftAccessor(tables: [Observations])
class ObservationDao extends DatabaseAccessor<AliyaDatabase>
    with _$ObservationDaoMixin {
  ObservationDao(super.db);

  Future<List<ObservationRow>> getAll() {
    return (select(observations)
          ..orderBy([(t) => OrderingTerm.asc(t.publishDate)]))
        .get();
  }

  Future<int> count() async {
    final c = countAll();
    final row = await (selectOnly(observations)..addColumns([c])).getSingle();
    return row.read(c) ?? 0;
  }

  Future<ObservationRow?> getById(String id) {
    return (select(observations)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  /// Today's observation by publish_date == today (YYYY-MM-DD).
  Future<ObservationRow?> getToday() {
    final now = DateTime.now();
    final today =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    // publish_date is not unique (only id is the PK). If content ever ships two
    // entries for the same date, take the first rather than throwing.
    return (select(observations)
          ..where((t) => t.publishDate.equals(today))
          ..limit(1))
        .getSingleOrNull();
  }

  Future<List<ObservationRow>> search(String query) {
    if (query.isEmpty) return Future.value(const []);
    return (select(observations)
          ..where((t) => t.content.like('%$query%'))
          ..orderBy([(t) => OrderingTerm.asc(t.publishDate)]))
        .get();
  }
}
