import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/security/nila_auth_service.dart';

enum NilaNotificationType {
  memory,
  reminder,
  message,
}

class NilaNotification {
  final String id;
  final String title;
  final String body;
  final NilaNotificationType type;
  final DateTime receivedAt;
  final bool isRead;

  const NilaNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.receivedAt,
    required this.isRead,
  });

  NilaNotification copyWith({bool? isRead}) {
    return NilaNotification(
      id: id,
      title: title,
      body: body,
      type: type,
      receivedAt: receivedAt,
      isRead: isRead ?? this.isRead,
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'type': type.name,
        'receivedAt': receivedAt.toIso8601String(),
        'isRead': isRead,
      };

  factory NilaNotification.fromJson(Map<String, dynamic> json) {
    return NilaNotification(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      type: NilaNotificationType.values.firstWhere(
        (type) => type.name == json['type'],
        orElse: () => NilaNotificationType.reminder,
      ),
      receivedAt: DateTime.parse(json['receivedAt'] as String),
      isRead: json['isRead'] as bool? ?? false,
    );
  }
}

class NilaNotificationService {
  NilaNotificationService._();

  static final NilaNotificationService instance = NilaNotificationService._();
  static const _storagePrefix = 'nila_notification_inbox_';

  String get _scopeKey =>
      NilaAuthService.instance.currentUser?.id ?? 'local_user';

  String _storageKey(String scopeKey) => '$_storagePrefix$scopeKey';

  Future<List<NilaNotification>> getNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_storageKey(_scopeKey)) ?? const [];
    final notifications = <NilaNotification>[];

    for (final item in raw) {
      try {
        notifications.add(
          NilaNotification.fromJson(
            jsonDecode(item) as Map<String, dynamic>,
          ),
        );
      } on FormatException {
        continue;
      } on TypeError {
        continue;
      }
    }

    final now = DateTime.now();
    notifications.removeWhere((item) => item.receivedAt.isAfter(now));
    notifications.sort((a, b) => b.receivedAt.compareTo(a.receivedAt));
    return notifications;
  }

  Future<int> getUnreadCount() async {
    final items = await getNotifications();
    return items.where((item) => !item.isRead).length;
  }

  Future<void> scheduleInboxEntry({
    required String id,
    required String title,
    required String body,
    required NilaNotificationType type,
    required DateTime receivedAt,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final items = await _readStored(prefs);
    final index = items.indexWhere((item) => item.id == id);
    final existing = index == -1 ? null : items[index];
    final notification = NilaNotification(
      id: id,
      title: title,
      body: body,
      type: type,
      receivedAt: receivedAt,
      isRead: existing?.isRead ?? false,
    );

    if (index == -1) {
      items.add(notification);
    } else {
      items[index] = notification;
    }

    await _save(prefs, items);
  }

  Future<void> removeScheduledEntry(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final items = await _readStored(prefs);
    items.removeWhere(
      (item) => item.id == id && item.receivedAt.isAfter(DateTime.now()),
    );
    await _save(prefs, items);
  }

  Future<void> markAsRead(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final items = await _readStored(prefs);
    final index = items.indexWhere((item) => item.id == id);
    if (index == -1 || items[index].isRead) return;
    items[index] = items[index].copyWith(isRead: true);
    await _save(prefs, items);
  }

  Future<void> markAllAsRead() async {
    final prefs = await SharedPreferences.getInstance();
    final items = await _readStored(prefs);
    final now = DateTime.now();
    final updated = items
        .map(
          (item) => item.receivedAt.isAfter(now)
              ? item
              : item.copyWith(isRead: true),
        )
        .toList();
    await _save(prefs, updated);
  }

  Future<void> clearReadNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final items = await _readStored(prefs);
    items.removeWhere((item) => item.isRead);
    await _save(prefs, items);
  }

  Future<List<NilaNotification>> _readStored(
    SharedPreferences prefs,
  ) async {
    final raw = prefs.getStringList(_storageKey(_scopeKey)) ?? const [];
    final items = <NilaNotification>[];
    for (final item in raw) {
      try {
        items.add(
          NilaNotification.fromJson(
            jsonDecode(item) as Map<String, dynamic>,
          ),
        );
      } on FormatException {
        continue;
      } on TypeError {
        continue;
      }
    }
    return items;
  }

  Future<void> _save(
    SharedPreferences prefs,
    List<NilaNotification> items,
  ) async {
    items.sort((a, b) => b.receivedAt.compareTo(a.receivedAt));
    await prefs.setStringList(
      _storageKey(_scopeKey),
      items.map((item) => jsonEncode(item.toJson())).toList(),
    );
  }
}
