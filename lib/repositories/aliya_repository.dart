import '../data/database.dart';
import '../data/daos/note_dao.dart';
import '../data/daos/observation_dao.dart';
import '../data/daos/stone_dao.dart';
import '../models/note.dart';
import '../models/observation.dart';
import '../models/saved_stone.dart';

abstract class AliyaRepository {
  Future<List<Observation>> getObservations();

  Future<List<SavedStoneWithObservation>> getSavedStones();
  Future<void> saveStone(String observationId);
  Future<void> removeStone(String observationId);
  Future<void> restoreStone(SavedStone stone);

  Future<List<Note>> getNotes();
  Future<void> addNote(Note note);
  Future<void> removeNote(String id);
}

class DriftAliyaRepository implements AliyaRepository {
  final AliyaDatabase _db;

  DriftAliyaRepository(this._db);

  ObservationDao get _observations => _db.observationDao;
  StoneDao get _stones => _db.stoneDao;
  NoteDao get _notes => _db.noteDao;

  @override
  Future<List<Observation>> getObservations() async {
    final rows = await _observations.getAll();
    return rows.map(Observation.fromRow).toList(growable: false);
  }

  @override
  Future<List<SavedStoneWithObservation>> getSavedStones() async {
    final joined = await _stones.list();
    return joined
        .map((j) => SavedStoneWithObservation(
              stone: SavedStone(
                observationId: j.stone.observationId,
                savedAt:
                    DateTime.tryParse(j.stone.savedAt) ?? DateTime.now(),
              ),
              observation: Observation.fromRow(j.observation),
            ))
        .toList(growable: false);
  }

  @override
  Future<void> saveStone(String observationId) =>
      _stones.save(observationId);

  @override
  Future<void> removeStone(String observationId) =>
      _stones.remove(observationId);

  @override
  Future<void> restoreStone(SavedStone stone) =>
      _stones.save(stone.observationId, at: stone.savedAt);

  @override
  Future<List<Note>> getNotes() async {
    final rows = await _notes.list();
    return rows
        .map((r) => Note(
              id: r.id,
              observationId: r.observationId,
              content: r.content,
              createdAt: DateTime.tryParse(r.createdAt) ?? DateTime.now(),
              updatedAt: DateTime.tryParse(r.updatedAt) ?? DateTime.now(),
            ))
        .toList(growable: false);
  }

  @override
  Future<void> addNote(Note note) {
    return _notes.create(NoteRow(
      id: note.id,
      observationId: note.observationId,
      content: note.content,
      createdAt: note.createdAt.toUtc().toIso8601String(),
      updatedAt: note.updatedAt.toUtc().toIso8601String(),
    ));
  }

  @override
  Future<void> removeNote(String id) => _notes.deleteById(id);
}
