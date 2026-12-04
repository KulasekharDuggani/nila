import 'dart:convert';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:uuid/uuid.dart';

import '../../notifications/memory_notification_service.dart';
import '../../notifications/nila_notification_service.dart';
import '../models/reminder.dart';

class ReminderService {
  static const String _storageKey = 'nila_reminders';

  final Uuid _uuid = const Uuid();
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  Future<List<NilaReminder>> getReminders() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_storageKey) ?? const [];
    final reminders = <NilaReminder>[];

    for (final entry in raw) {
      try {
        final json = jsonDecode(entry) as Map<String, dynamic>;
        reminders.add(NilaReminder.fromJson(json));
      } catch (_) {
        // Skip malformed entries.
      }
    }

    reminders.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      return a.scheduledAt.compareTo(b.scheduledAt);
    });

    return reminders;
  }

  Future<NilaReminder> addReminder({
    required String title,
    required String notes,
    required DateTime scheduledAt,
  }) async {
    final reminder = NilaReminder(
      id: _uuid.v4(),
      title: title.trim(),
      notes: notes.trim(),
      scheduledAt: scheduledAt,
      isCompleted: false,
      createdAt: DateTime.now(),
    );

    final reminders = await getReminders();
    reminders.insert(0, reminder);
    await _save(reminders);
    await _scheduleNotification(reminder);
    return reminder;
  }

  Future<void> toggleComplete(String id) async {
    final reminders = await getReminders();
    final index = reminders.indexWhere((r) => r.id == id);
    if (index == -1) return;

    final updated = reminders[index].copyWith(
      isCompleted: !reminders[index].isCompleted,
    );
    reminders[index] = updated;
    await _save(reminders);

    if (updated.isCompleted) {
      await _cancelNotification(updated.id);
      if (updated.scheduledAt.isAfter(DateTime.now())) {
        await NilaNotificationService.instance
            .removeScheduledEntry('reminder:${updated.id}');
      }
    } else {
      await _scheduleNotification(updated);
    }
  }

  Future<void> deleteReminder(String id) async {
    final reminders = await getReminders();
    final reminderIndex = reminders.indexWhere((item) => item.id == id);
    final reminder =
        reminderIndex == -1 ? null : reminders[reminderIndex];
    reminders.removeWhere((r) => r.id == id);
    await _save(reminders);
    await _cancelNotification(id);
    if (reminder != null && reminder.scheduledAt.isAfter(DateTime.now())) {
      await NilaNotificationService.instance
          .removeScheduledEntry('reminder:$id');
    }
  }

  Future<void> syncNotifications() async {
    final reminders = await getReminders();
    for (final reminder in reminders) {
      if (!reminder.isCompleted) {
        await _scheduleNotification(reminder);
      }
    }
  }

  Future<void> _save(List<NilaReminder> reminders) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = reminders.map((r) => jsonEncode(r.toJson())).toList();
    await prefs.setStringList(_storageKey, encoded);
  }

  Future<void> _scheduleNotification(NilaReminder reminder) async {
    if (!reminder.scheduledAt.isAfter(DateTime.now())) {
      await NilaNotificationService.instance.scheduleInboxEntry(
        id: 'reminder:${reminder.id}',
        title: 'NILA Reminder',
        body: reminder.title,
        type: NilaNotificationType.reminder,
        receivedAt: reminder.scheduledAt,
      );
      return;
    }
    try {
      await MemoryNotificationService.instance.initialize();
      final scheduledTz = tz.TZDateTime.from(reminder.scheduledAt, tz.local);
      await _notifications.zonedSchedule(
        id: _notificationId(reminder.id),
        title: 'NILA Reminder',
        body: reminder.title,
        scheduledDate: scheduledTz,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'nila_reminders',
            'Reminders',
            channelDescription: 'Scheduled NILA reminders',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: reminder.id,
      );
      await NilaNotificationService.instance.scheduleInboxEntry(
        id: 'reminder:${reminder.id}',
        title: 'NILA Reminder',
        body: reminder.title,
        type: NilaNotificationType.reminder,
        receivedAt: reminder.scheduledAt,
      );
    } catch (_) {
      // Ignore notification scheduling errors in tests/unsupported platforms.
    }
  }

  Future<void> _cancelNotification(String id) async {
    try {
      await _notifications.cancel(id: _notificationId(id));
    } catch (_) {
      // Ignore in tests/unsupported platforms.
    }
  }

  int _notificationId(String id) {
    var value = 31;
    for (final codeUnit in id.codeUnits) {
      value = (value * 31 + codeUnit) & 0x7fffffff;
    }
    return value == 0 ? 1 : value;
  }
}
