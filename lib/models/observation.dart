import 'dart:convert';

import '../data/database.dart' show ObservationRow;
import 'presentation.dart';

class Observation {
  final String id;
  final String publishDate;
  final String content;
  final String category;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;
  final PresentationMetadata? presentation;

  const Observation({
    required this.id,
    required this.publishDate,
    required this.content,
    required this.category,
    required this.tags,
    required this.createdAt,
    required this.updatedAt,
    this.presentation,
  });

  /// Backwards-compatible accessor for legacy call sites that referred to
  /// the observation's date. Matches the row's primary key.
  String get date => id;

  factory Observation.fromRow(ObservationRow row) {
    final tags = (row.tags ?? '')
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList(growable: false);

    final presentation = row.presentation != null
        ? PresentationMetadata.fromJson(
            jsonDecode(row.presentation!) as Map<String, dynamic>?)
        : null;

    return Observation(
      id: row.id,
      publishDate: row.publishDate,
      content: row.content,
      category: row.category,
      tags: tags,
      createdAt: DateTime.tryParse(row.createdAt) ?? DateTime.now(),
      updatedAt: DateTime.tryParse(row.updatedAt) ?? DateTime.now(),
      presentation: presentation,
    );
  }

  static String formatDate(DateTime d) =>
      "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";
}
