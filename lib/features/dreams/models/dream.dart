class Dream {
  final String id;
  final String title;
  final String description;
  final DateTime createdAt;
  final DateTime modifiedAt;

  const Dream({
    required this.id,
    required this.title,
    required this.description,
    required this.createdAt,
    required this.modifiedAt,
  });

  Dream copyWith({
    String? title,
    String? description,
    DateTime? modifiedAt,
  }) {
    return Dream(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      createdAt: createdAt,
      modifiedAt: modifiedAt ?? this.modifiedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
      'modifiedAt': modifiedAt.toIso8601String(),
    };
  }

  factory Dream.fromJson(Map<String, dynamic> json) {
    return Dream(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      modifiedAt: DateTime.parse(json['modifiedAt'] as String),
    );
  }
}