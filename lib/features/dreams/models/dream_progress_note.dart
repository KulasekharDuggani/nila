class DreamProgressNote {
  final String id;
  final String dreamId;
  final String text;
  final DateTime createdAt;

  const DreamProgressNote({
    required this.id,
    required this.dreamId,
    required this.text,
    required this.createdAt,
  });

  DreamProgressNote copyWith({
    String? text,
    DateTime? createdAt,
  }) {
    return DreamProgressNote(
      id: id,
      dreamId: dreamId,
      text: text ?? this.text,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'dreamId': dreamId,
      'text': text,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory DreamProgressNote.fromJson(
    Map<String, dynamic> json,
  ) {
    return DreamProgressNote(
      id: json['id'] as String,
      dreamId: json['dreamId'] as String,
      text: json['text'] as String,
      createdAt: DateTime.parse(
        json['createdAt'] as String,
      ),
    );
  }
}