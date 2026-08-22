import 'package:drift/drift.dart';

@DataClassName('ObservationRow')
class Observations extends Table {
  TextColumn get id => text()();
  TextColumn get publishDate => text().named('publish_date')();
  TextColumn get content => text()();
  TextColumn get category => text()();
  TextColumn get tags => text().nullable()();
  TextColumn get createdAt => text().named('created_at')();
  TextColumn get updatedAt => text().named('updated_at')();
  TextColumn get presentation => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SavedStoneRow')
class SavedStones extends Table {
  TextColumn get observationId => text().named('observation_id')
      .customConstraint('NOT NULL REFERENCES observations(id)')();
  TextColumn get savedAt => text().named('saved_at')();

  @override
  Set<Column> get primaryKey => {observationId};
}

@DataClassName('NoteRow')
class Notes extends Table {
  TextColumn get id => text()();
  TextColumn get observationId => text().named('observation_id').nullable()
      .customConstraint('REFERENCES observations(id)')();
  TextColumn get content => text()();
  TextColumn get createdAt => text().named('created_at')();
  TextColumn get updatedAt => text().named('updated_at')();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PreferenceRow')
class Preferences extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
