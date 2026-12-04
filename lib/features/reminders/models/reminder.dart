class NilaReminder {
  final String id;
  final String title;
  final String notes;
  final DateTime scheduledAt;
  final bool isCompleted;
  final DateTime createdAt;

  const NilaReminder({
    required this.id,
    required this.title,
    required this.notes,
    required this.scheduledAt,
    required this.isCompleted,
    required this.createdAt,
  });

  NilaReminder copyWith({
    String? title,
    String? notes,
    DateTime? scheduledAt,
    bool? isCompleted,
  }) {
    return NilaReminder(
      id: id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'notes': notes,
      'scheduledAt': scheduledAt.toIso8601String(),
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory NilaReminder.fromJson(Map<String, dynamic> json) {
    return NilaReminder(
      id: json['id'] as String,
      title: json['title'] as String,
      notes: (json['notes'] as String?) ?? '',
      scheduledAt: DateTime.parse(json['scheduledAt'] as String),
      isCompleted: (json['isCompleted'] as bool?) ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
