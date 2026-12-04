import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../security/memories/models/memory.dart';
import 'nila_notification_service.dart';

class MemoryNotificationService {
  MemoryNotificationService._();

  static final MemoryNotificationService instance =
      MemoryNotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    tz.initializeTimeZones();
    final timezone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timezone.identifier));

    const initializationSettings = InitializationSettings(
      android: AndroidInitializationSettings('ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );

    await _plugin.initialize(settings: initializationSettings);

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await android?.requestNotificationsPermission();

    _initialized = true;
  }

  Future<void> syncMemoryAnniversaries(List<Memory> memories) async {
    await initialize();

    for (final memory in memories) {
      await _scheduleMemoryAnniversary(memory);
    }
  }

  Future<void> _scheduleMemoryAnniversary(Memory memory) async {
    final now = tz.TZDateTime.now(tz.local);
    var year = now.year;
    var scheduled = _anniversaryFor(memory.createdAt, year);

    if (!scheduled.isAfter(now)) {
      year += 1;
      scheduled = _anniversaryFor(memory.createdAt, year);
    }

    final id = _notificationId(memory.id);

    await _plugin.zonedSchedule(
      id: id,
      title: 'A memory from this day',
      body: '${memory.title} • ${memory.createdAt.year}',
      scheduledDate: scheduled,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'memory_anniversaries',
          'Memory anniversaries',
          channelDescription: 'Yearly reminders for saved memories',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dateAndTime,
      payload: memory.id,
    );
    await NilaNotificationService.instance.scheduleInboxEntry(
      id: 'memory:${memory.id}:$year',
      title: 'A memory from this day',
      body: '${memory.title} • ${memory.createdAt.year}',
      type: NilaNotificationType.memory,
      receivedAt: scheduled.toLocal(),
    );
  }

  tz.TZDateTime _anniversaryFor(DateTime original, int year) {
    final month = original.month;
    final day = _safeDay(year, month, original.day);
    return tz.TZDateTime(tz.local, year, month, day, 9);
  }

  int _safeDay(int year, int month, int day) {
    final lastDay = DateTime(year, month + 1, 0).day;
    return day > lastDay ? lastDay : day;
  }

  int _notificationId(String id) {
    var value = 17;
    for (final codeUnit in id.codeUnits) {
      value = (value * 31 + codeUnit) & 0x7fffffff;
    }
    return value == 0 ? 1 : value;
  }
}
