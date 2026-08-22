import 'package:drift/drift.dart';

import '../database.dart';
import '../tables.dart';

part 'stone_dao.g.dart';

class SavedStoneJoin {
  final SavedStoneRow stone;
  final ObservationRow observation;
  const SavedStoneJoin({required this.stone, required this.observation});
}

@DriftAccessor(tables: [SavedStones, Observations])
class StoneDao extends DatabaseAccessor<AppDatabase> with _$StoneDaoMixin {
  StoneDao(super.db);

  Future<void> save(String observationId, {DateTime? at}) {
    final ts = (at ?? DateTime.now()).toUtc().toIso8601String();
    return into(savedStones).insertOnConflictUpdate(
      SavedStonesCompanion.insert(observationId: observationId, savedAt: ts),
    );
  }

  Future<int> remove(String observationId) {
    return (delete(savedStones)
          ..where((t) => t.observationId.equals(observationId)))
        .go();
  }

  /// Test-data helper: drops every saved stone.
  Future<void> clear() => delete(savedStones).go();

  Future<bool> exists(String observationId) async {
    final row = await (select(savedStones)
          ..where((t) => t.observationId.equals(observationId))
          ..limit(1))
        .getSingleOrNull();
    return row != null;
  }

  /// All saved stones joined with their observation rows, newest first.
  Future<List<SavedStoneJoin>> list() async {
    final query = select(savedStones).join([
      innerJoin(observations,
          observations.id.equalsExp(savedStones.observationId)),
    ])
      ..orderBy([OrderingTerm.desc(savedStones.savedAt)]);

    final rows = await query.get();
    return rows
        .map((r) => SavedStoneJoin(
              stone: r.readTable(savedStones),
              observation: r.readTable(observations),
            ))
        .toList();
  }
}
