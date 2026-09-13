class Memory {
  final String id;
  final String title;
  final String description;
  final String category;
  final DateTime createdAt;
  final DateTime modifiedAt;

  const Memory({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.createdAt,
    required this.modifiedAt,
  });

  Memory copyWith({
    String? title,
    String? description,
    String? category,
    DateTime? modifiedAt,
  }) {
    return Memory(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      createdAt: createdAt,
      modifiedAt: modifiedAt ?? this.modifiedAt,
    );
  }
}

const memoryCategories = <String>[
  'Personal',
  'Family',
  'Education',
  'Work',
  'Other',
];
