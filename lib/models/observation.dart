import 'dart:convert';

import '../composition/auto_presentation.dart';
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
  final PresentationMetadata? _rawPresentation;

  const Observation({
    required this.id,
    required this.publishDate,
    required this.content,
    required this.category,
    required this.tags,
    required this.createdAt,
    required this.updatedAt,
    PresentationMetadata? presentation,
  }) : _rawPresentation = presentation;

  String get date => id;

  PresentationMetadata get presentation {
    return _rawPresentation ??
        assignPresentation(
          observation: this,
          seed: id.hashCode,
        );
  }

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
