import 'observation.dart';

class SavedStone {
  final String observationId;
  final DateTime savedAt;

  const SavedStone({
    required this.observationId,
    required this.savedAt,
  });
}

/// Convenience pair returned by repository/controller so screens can render
/// a saved stone with its observation text without a second async hop.
class SavedStoneWithObservation {
  final SavedStone stone;
  final Observation observation;

  const SavedStoneWithObservation({
    required this.stone,
    required this.observation,
  });

  String get id => stone.observationId;
  String get text => observation.content;
  DateTime get savedAt => stone.savedAt;
}
