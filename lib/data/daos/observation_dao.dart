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
}
