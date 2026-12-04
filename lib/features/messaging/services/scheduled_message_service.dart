import 'dart:convert';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

import '../../notifications/memory_notification_service.dart';
import '../../notifications/nila_notification_service.dart';
import '../models/scheduled_message.dart';

class AppLinkResult {
  final bool success;
  final String? warningMessage;

  const AppLinkResult({
    required this.success,
    this.warningMessage,
  });
}

class ScheduledMessageService {
  static const String _messagesKey = 'nila_scheduled_messages';
  static const String _linkedAppsKey = 'nila_linked_messaging_apps';

  final Uuid _uuid = const Uuid();
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static const List<MessageOccasionTemplate> occasionTemplates = [
    MessageOccasionTemplate(
      referenceLabel: 'Happy Birthday, x name',
      insertText: 'Happy Birthday ',
    ),
    MessageOccasionTemplate(
      referenceLabel: 'Happy Anniversary, x name',
      insertText: 'Happy Anniversary ',
    ),
    MessageOccasionTemplate(
      referenceLabel: 'Congratulations, x name',
      insertText: 'Congratulations ',
    ),
    MessageOccasionTemplate(
      referenceLabel: 'Good Morning, x name',
      insertText: 'Good Morning ',
    ),
    MessageOccasionTemplate(
      referenceLabel: 'Thank You, x name',
      insertText: 'Thank you ',
    ),
    MessageOccasionTemplate(
      referenceLabel: 'Get Well Soon, x name',
      insertText: 'Get well soon ',
    ),
  ];

  static const List<MessagingAppLink> availableAppCatalog = [
    MessagingAppLink(
      id: 'whatsapp',
      name: 'WhatsApp',
      testUri: 'whatsapp://send?text=hello',
      supportsDirectMessage: true,
    ),
    MessagingAppLink(
      id: 'sms',
      name: 'SMS',
      testUri: 'sms:?body=hello',
      supportsDirectMessage: true,
    ),
    MessagingAppLink(
      id: 'telegram',
      name: 'Telegram',
      testUri: 'tg://msg?text=hello',
      supportsDirectMessage: true,
    ),
    MessagingAppLink(
      id: 'instagram',
      name: 'Instagram',
      testUri: 'instagram://app',
      supportsDirectMessage: false,
    ),
    MessagingAppLink(
      id: 'snapchat',
      name: 'Snapchat',
      testUri: 'snapchat://',
      supportsDirectMessage: false,
    ),
  ];

  Future<List<MessagingAppLink>> getLinkedApps() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_linkedAppsKey);
    if (raw == null) {
      return const [];
    }

    final apps = <MessagingAppLink>[];
    for (final item in raw) {
      try {
        apps.add(
          MessagingAppLink.fromJson(jsonDecode(item) as Map<String, dynamic>),
        );
      } catch (_) {
        // Ignore malformed entries.
      }
    }
    return apps;
  }

  Future<void> _saveLinkedApps(List<MessagingAppLink> apps) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = apps.map((a) => jsonEncode(a.toJson())).toList();
    await prefs.setStringList(_linkedAppsKey, encoded);
  }

  Future<AppLinkResult> tryLinkApp(MessagingAppLink candidate) async {
    if (!candidate.supportsDirectMessage) {
      return AppLinkResult(
        success: false,
        warningMessage:
            "We can't provide the service with ${candidate.name}. ${candidate.name} does not allow external apps to connect or schedule messages.",
      );
    }

    bool canConnect = false;
    try {
      final uri = Uri.tryParse(candidate.testUri);
      if (uri != null) {
        canConnect = await canLaunchUrl(uri);
      }
    } catch (_) {
      canConnect = false;
    }

    if (!canConnect) {
      return AppLinkResult(
        success: false,
        warningMessage:
            "We can't provide the service with ${candidate.name}. ${candidate.name} is not installed or could not be connected on this device.",
      );
    }

    final existing = await getLinkedApps();
    if (!existing.any((a) => a.id == candidate.id)) {
      existing.add(candidate.copyWith(isLinked: true));
      await _saveLinkedApps(existing);
    }

    return const AppLinkResult(success: true);
  }

  Future<void> unlinkApp(String appId) async {
    final existing = await getLinkedApps();
    existing.removeWhere((a) => a.id == appId);
    await _saveLinkedApps(existing);
  }

  Future<List<ScheduledMessage>> getScheduledMessages() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_messagesKey) ?? const [];
    final items = <ScheduledMessage>[];

    for (final entry in raw) {
      try {
        items.add(
          ScheduledMessage.fromJson(jsonDecode(entry) as Map<String, dynamic>),
        );
      } catch (_) {
        // Skip invalid entries.
      }
    }

    items.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    return items;
  }

  Future<ScheduledMessage> addScheduledMessage({
    required String recipientName,
    required String message,
    required List<String> targetAppIds,
    required DateTime scheduledAt,
  }) async {
    final item = ScheduledMessage(
      id: _uuid.v4(),
      recipientName: recipientName.trim(),
      message: message.trim(),
      targetAppIds: targetAppIds,
      scheduledAt: scheduledAt,
      isSent: false,
      createdAt: DateTime.now(),
    );

    final items = await getScheduledMessages();
    items.insert(0, item);
    await _saveMessages(items);
    await _scheduleNotification(item);
    return item;
  }

  Future<void> deleteScheduledMessage(String id) async {
    final items = await getScheduledMessages();
    final itemIndex = items.indexWhere((message) => message.id == id);
    final item = itemIndex == -1 ? null : items[itemIndex];
    items.removeWhere((m) => m.id == id);
    await _saveMessages(items);
    try {
      await _notifications.cancel(id: _notificationId(id));
    } catch (_) {
      // Ignore on unsupported platforms.
    }
    if (item != null && item.scheduledAt.isAfter(DateTime.now())) {
      await NilaNotificationService.instance
          .removeScheduledEntry('message:$id');
    }
  }

  Future<void> syncNotifications() async {
    final messages = await getScheduledMessages();
    for (final message in messages) {
      if (!message.isSent) {
        await _scheduleNotification(message);
      }
    }
  }

  Future<void> markAsSent(String id) async {
    final items = await getScheduledMessages();
    final index = items.indexWhere((m) => m.id == id);
    if (index == -1) return;
    items[index] = items[index].copyWith(isSent: true);
    await _saveMessages(items);
  }

  Future<bool> launchInApp(
    MessagingAppLink app,
    ScheduledMessage scheduled,
  ) async {
    final fullText = scheduled.recipientName.isEmpty
        ? scheduled.message
        : '${scheduled.message} (${scheduled.recipientName})';
    final encodedText = Uri.encodeComponent(fullText);

    final Uri targetUri;
    switch (app.id) {
      case 'whatsapp':
        targetUri = Uri.parse('whatsapp://send?text=$encodedText');
      case 'sms':
        targetUri = Uri.parse('sms:?body=$encodedText');
      case 'telegram':
        targetUri = Uri.parse('tg://msg?text=$encodedText');
      default:
        final base = app.testUri.split('?').first;
        targetUri = Uri.parse('$base?text=$encodedText');
    }

    return launchUrl(targetUri, mode: LaunchMode.externalApplication);
  }

  Future<void> _saveMessages(List<ScheduledMessage> items) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = items.map((m) => jsonEncode(m.toJson())).toList();
    await prefs.setStringList(_messagesKey, encoded);
  }

  Future<void> _scheduleNotification(ScheduledMessage item) async {
    if (!item.scheduledAt.isAfter(DateTime.now())) {
      if (!item.isSent) {
        await NilaNotificationService.instance.scheduleInboxEntry(
          id: 'message:${item.id}',
          title: item.recipientName.isEmpty
              ? 'Scheduled NILA Message'
              : 'Message for ${item.recipientName}',
          body: item.message,
          type: NilaNotificationType.message,
          receivedAt: item.scheduledAt,
        );
      }
      return;
    }
    try {
      await MemoryNotificationService.instance.initialize();
      final scheduledTz = tz.TZDateTime.from(item.scheduledAt, tz.local);
      await _notifications.zonedSchedule(
        id: _notificationId(item.id),
        title: item.recipientName.isEmpty
            ? 'Scheduled NILA Message'
            : 'Message for ${item.recipientName}',
        body: item.message,
        scheduledDate: scheduledTz,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'nila_scheduled_messages',
            'Scheduled Messages',
            channelDescription: 'Scheduled message reminders from NILA',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: item.id,
      );
    } catch (_) {
      // Ignore in tests/unsupported platforms.
    }
    await NilaNotificationService.instance.scheduleInboxEntry(
      id: 'message:${item.id}',
      title: item.recipientName.isEmpty
          ? 'Scheduled NILA Message'
          : 'Message for ${item.recipientName}',
      body: item.message,
      type: NilaNotificationType.message,
      receivedAt: item.scheduledAt,
    );
  }

  int _notificationId(String id) {
    var value = 53;
    for (final codeUnit in id.codeUnits) {
      value = (value * 31 + codeUnit) & 0x7fffffff;
    }
    return value == 0 ? 1 : value;
  }
}
