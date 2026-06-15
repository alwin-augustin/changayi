class Observation {
  final String date;
  final String category;
  final List<String> tags;
  final String content;

  const Observation({
    required this.date,
    required this.category,
    required this.tags,
    required this.content,
  });

  Observation copyWith({
    String? date,
    String? category,
    List<String>? tags,
    String? content,
  }) {
    return Observation(
      date: date ?? this.date,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      content: content ?? this.content,
    );
  }

  factory Observation.fromJson(Map<String, dynamic> json) {
    return Observation(
      date: json['date'] as String,
      category: json['category'] as String,
      tags: List<String>.from(json['tags'] as List),
      content: json['content'] as String,
    );
  }
}
