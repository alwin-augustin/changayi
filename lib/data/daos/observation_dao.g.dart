// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'observation_dao.dart';

// ignore_for_file: type=lint
mixin _$ObservationDaoMixin on DatabaseAccessor<AliyaDatabase> {
  $ObservationsTable get observations => attachedDatabase.observations;
  ObservationDaoManager get managers => ObservationDaoManager(this);
}

class ObservationDaoManager {
  final _$ObservationDaoMixin _db;
  ObservationDaoManager(this._db);
  $$ObservationsTableTableManager get observations =>
      $$ObservationsTableTableManager(_db.attachedDatabase, _db.observations);
}
