class Dream {
  final String id;
  final String title;
  final String description;

  /// The NILA user who owns this dream.
  final String ownerUserId;

  /// NILA user IDs collaborating on this dream.
  final List<String> collaboratorUserIds;

  /// Target month and year are required for collaborative dreams.
  final int targetMonth;
  final int targetYear;

  /// Optional exact target date.
  final DateTime? targetDate;

  /// Whether this dream has been completed.
  final bool isCompleted;

  /// The date and time when this dream was completed.
  final DateTime? completedAt;

  final DateTime createdAt;
  final DateTime modifiedAt;

  const Dream({
    required this.id,
    required this.title,
    required this.description,
    required this.ownerUserId,
    required this.collaboratorUserIds,
    required this.targetMonth,
    required this.targetYear,
    this.targetDate,
    required this.isCompleted,
    this.completedAt,
    required this.createdAt,
    required this.modifiedAt,
  });

  Dream copyWith({
    String? title,
    String? description,
    String? ownerUserId,
    List<String>? collaboratorUserIds,
    int? targetMonth,
    int? targetYear,
    DateTime? targetDate,
    bool? isCompleted,
    DateTime? completedAt,
    DateTime? modifiedAt,
    bool clearCompletedAt = false,
  }) {
    return Dream(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      collaboratorUserIds:
          collaboratorUserIds ?? this.collaboratorUserIds,
      targetMonth: targetMonth ?? this.targetMonth,
      targetYear: targetYear ?? this.targetYear,
      targetDate: targetDate ?? this.targetDate,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: clearCompletedAt
          ? null
          : completedAt ?? this.completedAt,
      createdAt: createdAt,
      modifiedAt: modifiedAt ?? this.modifiedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'ownerUserId': ownerUserId,
      'collaboratorUserIds': collaboratorUserIds,
      'targetMonth': targetMonth,
      'targetYear': targetYear,
      'targetDate': targetDate?.toIso8601String(),
      'isCompleted': isCompleted,
      'completedAt': completedAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'modifiedAt': modifiedAt.toIso8601String(),
    };
  }

  factory Dream.fromJson(Map<String, dynamic> json) {
    final rawCollaborators = json['collaboratorUserIds'];

    return Dream(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,

      // Backward-compatible defaults for existing dreams.
      ownerUserId: json['ownerUserId'] as String? ?? '',
      collaboratorUserIds: rawCollaborators is List
          ? rawCollaborators.map((item) => item.toString()).toList()
          : <String>[],

      // Existing dreams did not have a target.
      // These defaults allow them to continue loading.
      targetMonth: json['targetMonth'] as int? ?? 1,
      targetYear: json['targetYear'] as int? ?? 2000,

      targetDate: json['targetDate'] == null
          ? null
          : DateTime.tryParse(
              json['targetDate'] as String,
            ),

      // Existing dreams are considered incomplete.
      isCompleted: json['isCompleted'] as bool? ?? false,

      completedAt: json['completedAt'] == null
          ? null
          : DateTime.tryParse(
              json['completedAt'] as String,
            ),

      createdAt: DateTime.parse(
        json['createdAt'] as String,
      ),
      modifiedAt: DateTime.parse(
        json['modifiedAt'] as String,
      ),
    );
  }
}