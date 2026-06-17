import 'package:drift/drift.dart';

import '../database.dart';
import '../tables.dart';

part 'note_dao.g.dart';

@DriftAccessor(tables: [Notes])
class NoteDao extends DatabaseAccessor<AliyaDatabase> with _$NoteDaoMixin {
  NoteDao(super.db);

  Future<List<NoteRow>> list() {
    return (select(notes)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
  }

  Future<void> create(NoteRow note) {
    return into(notes).insert(
      NotesCompanion.insert(
        id: note.id,
        content: note.content,
        observationId: Value(note.observationId),
        createdAt: note.createdAt,
        updatedAt: note.updatedAt,
      ),
      mode: InsertMode.insertOrReplace,
    );
  }

  Future<int> deleteById(String id) {
    return (delete(notes)..where((t) => t.id.equals(id))).go();
  }
}
