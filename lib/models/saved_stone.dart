class SavedStone {
  final String id;
  final String text;
  final String date;

  const SavedStone({
    required this.id,
    required this.text,
    required this.date,
  });

  SavedStone copyWith({
    String? id,
    String? text,
    String? date,
  }) {
    return SavedStone(
      id: id ?? this.id,
      text: text ?? this.text,
      date: date ?? this.date,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'date': date,
    };
  }

  factory SavedStone.fromJson(Map<String, dynamic> json) {
    return SavedStone(
      id: json['id'] as String,
      text: json['text'] as String,
      date: json['date'] as String,
    );
  }
}
