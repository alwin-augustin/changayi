// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stone_dao.dart';

// ignore_for_file: type=lint
mixin _$StoneDaoMixin on DatabaseAccessor<AliyaDatabase> {
  $ObservationsTable get observations => attachedDatabase.observations;
  $SavedStonesTable get savedStones => attachedDatabase.savedStones;
  StoneDaoManager get managers => StoneDaoManager(this);
}

class StoneDaoManager {
  final _$StoneDaoMixin _db;
  StoneDaoManager(this._db);
  $$ObservationsTableTableManager get observations =>
      $$ObservationsTableTableManager(_db.attachedDatabase, _db.observations);
  $$SavedStonesTableTableManager get savedStones =>
      $$SavedStonesTableTableManager(_db.attachedDatabase, _db.savedStones);
}
