enum NilaConnectionStatus {
  pending,
  accepted,
  declined,
  blocked,
}

class NilaConnection {
  final String id;
  final String requesterUserId;
  final String recipientUserId;
  final NilaConnectionStatus status;
  final DateTime createdAt;
  final DateTime modifiedAt;

  const NilaConnection({
    required this.id,
    required this.requesterUserId,
    required this.recipientUserId,
    required this.status,
    required this.createdAt,
    required this.modifiedAt,
  });

  NilaConnection copyWith({
    NilaConnectionStatus? status,
    DateTime? modifiedAt,
  }) {
    return NilaConnection(
      id: id,
      requesterUserId: requesterUserId,
      recipientUserId: recipientUserId,
      status: status ?? this.status,
      createdAt: createdAt,
      modifiedAt: modifiedAt ?? this.modifiedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'requesterUserId': requesterUserId,
      'recipientUserId': recipientUserId,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'modifiedAt': modifiedAt.toIso8601String(),
    };
  }

  factory NilaConnection.fromJson(
    Map<String, dynamic> json,
  ) {
    return NilaConnection(
      id: json['id'] as String,
      requesterUserId:
          json['requesterUserId'] as String,
      recipientUserId:
          json['recipientUserId'] as String,
      status: NilaConnectionStatus.values.firstWhere(
        (value) => value.name == json['status'],
        orElse: () => NilaConnectionStatus.pending,
      ),
      createdAt:
          DateTime.parse(json['createdAt'] as String),
      modifiedAt:
          DateTime.parse(json['modifiedAt'] as String),
    );
  }
}