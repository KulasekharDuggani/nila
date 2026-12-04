class NilaCircle {
  final String id;

  /// The accepted NILA connection this Circle belongs to.
  final String connectionId;

  /// User IDs participating in this Circle.
  /// For the first version this will normally contain two users.
  final List<String> participantUserIds;

  /// Optional custom name for the Circle.
  final String name;

  /// Date when the Circle was created.
  final DateTime createdAt;

  /// Date of the most recent Pulse activity.
  final DateTime? lastPulseAt;

  /// Dates on which the Circle was successfully maintained.
  ///
  /// Stored as YYYY-MM-DD strings so streak calculation
  /// is independent of the exact time of day.
  final List<String> activeDates;

  const NilaCircle({
    required this.id,
    required this.connectionId,
    required this.participantUserIds,
    required this.name,
    required this.createdAt,
    required this.lastPulseAt,
    required this.activeDates,
  });

  NilaCircle copyWith({
    String? name,
    DateTime? lastPulseAt,
    List<String>? activeDates,
  }) {
    return NilaCircle(
      id: id,
      connectionId: connectionId,
      participantUserIds: participantUserIds,
      name: name ?? this.name,
      createdAt: createdAt,
      lastPulseAt: lastPulseAt ?? this.lastPulseAt,
      activeDates: activeDates ?? this.activeDates,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'connectionId': connectionId,
      'participantUserIds': participantUserIds,
      'name': name,
      'createdAt': createdAt.toIso8601String(),
      'lastPulseAt': lastPulseAt?.toIso8601String(),
      'activeDates': activeDates,
    };
  }

  factory NilaCircle.fromJson(
    Map<String, dynamic> json,
  ) {
    return NilaCircle(
      id: json['id'] as String,
      connectionId: json['connectionId'] as String,
      participantUserIds:
          List<String>.from(json['participantUserIds'] as List),
      name: json['name'] as String,
      createdAt: DateTime.parse(
        json['createdAt'] as String,
      ),
      lastPulseAt: json['lastPulseAt'] == null
          ? null
          : DateTime.parse(
              json['lastPulseAt'] as String,
            ),
      activeDates:
          List<String>.from(json['activeDates'] as List),
    );
  }
}