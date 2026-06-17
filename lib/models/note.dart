class Note {
  final String id;
  final String? observationId;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Note({
    required this.id,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
    this.observationId,
  });

  /// Legacy accessor: many UI sites referenced `note.date`. Treat the
  /// creation timestamp as the displayed date.
  DateTime get date => createdAt;
}
