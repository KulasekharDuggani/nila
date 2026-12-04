import 'package:flutter/material.dart';

import '../../app/theme/nila_colors.dart';
import '../../app/theme/nila_spacing.dart';
import '../../app/theme/nila_text_style.dart';
import 'nila_notification_service.dart';

class NilaNotificationsScreen extends StatefulWidget {
  const NilaNotificationsScreen({super.key});

  @override
  State<NilaNotificationsScreen> createState() =>
      _NilaNotificationsScreenState();
}

class _NilaNotificationsScreenState extends State<NilaNotificationsScreen> {
  final NilaNotificationService _service = NilaNotificationService.instance;

  List<NilaNotification> _notifications = const [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    try {
      final notifications = await _service.getNotifications();
      if (!mounted) return;
      setState(() {
        _notifications = notifications;
        _isLoading = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'Could not load notifications: $error';
      });
    }
  }

  Future<void> _markAllAsRead() async {
    try {
      await _service.markAllAsRead();
      await _loadNotifications();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not update notifications: $error';
      });
    }
  }

  Future<void> _markAsRead(String id) async {
    try {
      await _service.markAsRead(id);
      await _loadNotifications();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not update notifications: $error';
      });
    }
  }

  String _dateLabel(DateTime date) {
    final local = date.toLocal();
    final today = DateTime.now();
    if (local.year == today.year &&
        local.month == today.month &&
        local.day == today.day) {
      return 'Today • ${_timeLabel(local)}';
    }
    return '${local.day}/${local.month}/${local.year} • ${_timeLabel(local)}';
  }

  String _timeLabel(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute ${date.hour >= 12 ? 'PM' : 'AM'}';
  }

  IconData _iconFor(NilaNotificationType type) {
    return switch (type) {
      NilaNotificationType.memory => Icons.auto_awesome_outlined,
      NilaNotificationType.reminder => Icons.alarm_outlined,
      NilaNotificationType.message => Icons.schedule_send_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = _notifications
        .where((notification) => !notification.isRead)
        .length;

    return Scaffold(
      backgroundColor: NilaColors.background,
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: _markAllAsRead,
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(NilaSpacing.lg),
                child: Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ),
            )
          : _notifications.isEmpty
          ? Center(
              child: Padding(
                padding: EdgeInsets.all(NilaSpacing.xl),
                child: Text(
                  'You have no NILA notifications yet.',
                  style: NilaTextStyles.body,
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadNotifications,
              child: ListView.separated(
                padding: const EdgeInsets.all(NilaSpacing.lg),
                itemCount: _notifications.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: NilaSpacing.sm),
                itemBuilder: (context, index) {
                  final notification = _notifications[index];
                  return InkWell(
                    onTap: notification.isRead
                        ? null
                        : () => _markAsRead(notification.id),
                    borderRadius: BorderRadius.circular(NilaSpacing.cardRadius),
                    child: Container(
                      padding: const EdgeInsets.all(NilaSpacing.md),
                      decoration: BoxDecoration(
                        color: NilaColors.surface,
                        borderRadius: BorderRadius.circular(
                          NilaSpacing.cardRadius,
                        ),
                        border: Border.all(
                          color: notification.isRead
                              ? NilaColors.surfaceElevated
                              : NilaColors.primaryBlue.withValues(alpha: 0.55),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            _iconFor(notification.type),
                            color: NilaColors.primaryBlue,
                          ),
                          const SizedBox(width: NilaSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  notification.title,
                                  style: NilaTextStyles.sectionTitle,
                                ),
                                const SizedBox(height: NilaSpacing.xs),
                                Text(
                                  notification.body,
                                  style: NilaTextStyles.body,
                                ),
                                const SizedBox(height: NilaSpacing.sm),
                                Text(
                                  _dateLabel(notification.receivedAt),
                                  style: NilaTextStyles.caption,
                                ),
                              ],
                            ),
                          ),
                          if (!notification.isRead)
                            Padding(
                              padding: EdgeInsets.only(
                                left: NilaSpacing.sm,
                                top: 6,
                              ),
                              child: Icon(
                                Icons.circle,
                                color: NilaColors.primaryBlue,
                                size: 9,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
