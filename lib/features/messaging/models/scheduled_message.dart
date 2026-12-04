class MessageOccasionTemplate {
  final String referenceLabel;
  final String insertText;

  const MessageOccasionTemplate({
    required this.referenceLabel,
    required this.insertText,
  });
}

class MessagingAppLink {
  final String id;
  final String name;
  final String testUri;
  final bool supportsDirectMessage;
  final bool isLinked;

  const MessagingAppLink({
    required this.id,
    required this.name,
    required this.testUri,
    required this.supportsDirectMessage,
    this.isLinked = false,
  });

  MessagingAppLink copyWith({bool? isLinked}) {
    return MessagingAppLink(
      id: id,
      name: name,
      testUri: testUri,
      supportsDirectMessage: supportsDirectMessage,
      isLinked: isLinked ?? this.isLinked,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'testUri': testUri,
      'supportsDirectMessage': supportsDirectMessage,
      'isLinked': isLinked,
    };
  }

  factory MessagingAppLink.fromJson(Map<String, dynamic> json) {
    return MessagingAppLink(
      id: json['id'] as String,
      name: json['name'] as String,
      testUri: json['testUri'] as String,
      supportsDirectMessage: (json['supportsDirectMessage'] as bool?) ?? false,
      isLinked: (json['isLinked'] as bool?) ?? false,
    );
  }
}

class ScheduledMessage {
  final String id;
  final String recipientName;
  final String message;
  final List<String> targetAppIds;
  final DateTime scheduledAt;
  final bool isSent;
  final DateTime createdAt;

  const ScheduledMessage({
    required this.id,
    required this.recipientName,
    required this.message,
    required this.targetAppIds,
    required this.scheduledAt,
    required this.isSent,
    required this.createdAt,
  });

  ScheduledMessage copyWith({bool? isSent}) {
    return ScheduledMessage(
      id: id,
      recipientName: recipientName,
      message: message,
      targetAppIds: targetAppIds,
      scheduledAt: scheduledAt,
      isSent: isSent ?? this.isSent,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'recipientName': recipientName,
      'message': message,
      'targetAppIds': targetAppIds,
      'scheduledAt': scheduledAt.toIso8601String(),
      'isSent': isSent,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ScheduledMessage.fromJson(Map<String, dynamic> json) {
    return ScheduledMessage(
      id: json['id'] as String,
      recipientName: (json['recipientName'] as String?) ?? '',
      message: json['message'] as String,
      targetAppIds: List<String>.from(
        (json['targetAppIds'] as List?) ?? const <String>[],
      ),
      scheduledAt: DateTime.parse(json['scheduledAt'] as String),
      isSent: (json['isSent'] as bool?) ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
