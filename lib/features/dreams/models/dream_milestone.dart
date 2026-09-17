class DreamMilestone {
  final String id;
  final String dreamId;
  final String title;
  final String description;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime? completedAt;

  const DreamMilestone({
    required this.id,
    required this.dreamId,
    required this.title,
    required this.description,
    required this.isCompleted,
    required this.createdAt,
    this.completedAt,
  });

  DreamMilestone copyWith({
    String? title,
    String? description,
    bool? isCompleted,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return DreamMilestone(
      id: id,
      dreamId: dreamId,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt,
      completedAt:
          clearCompletedAt
              ? null
              : completedAt ?? this.completedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'dreamId': dreamId,
      'title': title,
      'description': description,
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  factory DreamMilestone.fromJson(Map<String, dynamic> json) {
    return DreamMilestone(
      id: json['id'] as String,
      dreamId: json['dreamId'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      isCompleted: json['isCompleted'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      completedAt: json['completedAt'] == null
          ? null
          : DateTime.tryParse(
              json['completedAt'] as String,
            ),
    );
  }
}