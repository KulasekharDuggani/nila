class AssistantIdentity {
  final String name;
  final String pronunciation;
  final String personality;

  const AssistantIdentity({
    required this.name,
    required this.pronunciation,
    required this.personality,
  });

  AssistantIdentity copyWith({
    String? name,
    String? pronunciation,
    String? personality,
  }) {
    return AssistantIdentity(
      name: name ?? this.name,
      pronunciation: pronunciation ?? this.pronunciation,
      personality: personality ?? this.personality,
    );
  }
}