class NilaUser {
  final String userId;
  final String nilaId;
  final String username;
  final String displayName;
  final DateTime createdAt;

  const NilaUser({
    required this.userId,
    required this.nilaId,
    required this.username,
    required this.displayName,
    required this.createdAt,
  });

  NilaUser copyWith({
    String? username,
    String? displayName,
  }) {
    return NilaUser(
      userId: userId,
      nilaId: nilaId,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'nilaId': nilaId,
      'username': username,
      'displayName': displayName,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory NilaUser.fromJson(Map<String, dynamic> json) {
    return NilaUser(
      userId: json['userId'] as String,
      nilaId: json['nilaId'] as String,
      username: json['username'] as String,
      displayName: json['displayName'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}