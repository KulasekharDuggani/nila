import 'package:flutter/material.dart';

import '../../app/theme/nila_colors.dart';
import '../../app/theme/nila_spacing.dart';
import '../../app/theme/nila_text_style.dart';
import 'models/scheduled_message.dart';
import 'services/scheduled_message_service.dart';

class ScheduledMessagesScreen extends StatefulWidget {
  const ScheduledMessagesScreen({super.key});

  @override
  State<ScheduledMessagesScreen> createState() =>
      _ScheduledMessagesScreenState();
}

class _ScheduledMessagesScreenState extends State<ScheduledMessagesScreen> {
  final ScheduledMessageService _service = ScheduledMessageService();
  final TextEditingController _recipientController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();

  List<MessagingAppLink> _linkedApps = const [];
  final Set<String> _selectedAppIds = {};
  List<ScheduledMessage> _messages = const [];
  DateTime _scheduledAt = DateTime.now().add(const Duration(hours: 1));
  bool _isLoading = true;
  String? _appWarning;
  String? _formError;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _recipientController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final apps = await _service.getLinkedApps();
    final messages = await _service.getScheduledMessages();
    if (!mounted) return;
    setState(() {
      _linkedApps = apps;
      _messages = messages;
      _selectedAppIds.removeWhere(
        (id) => !apps.any((app) => app.id == id),
      );
      if (_selectedAppIds.isEmpty && apps.isNotEmpty) {
        _selectedAppIds.add(apps.first.id);
      }
      _isLoading = false;
    });
  }

  void _applyTemplate(MessageOccasionTemplate template) {
    setState(() {
      _messageController.text = template.insertText;
      _messageController.selection = TextSelection.fromPosition(
        TextPosition(offset: _messageController.text.length),
      );
      _formError = null;
    });
  }

  Future<void> _openAddAppSheet() async {
    final customNameController = TextEditingController();
    final customSchemeController = TextEditingController();

    final selected = await showModalBottomSheet<MessagingAppLink>(
      context: context,
      isScrollControlled: true,
      backgroundColor: NilaColors.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              NilaSpacing.lg,
              NilaSpacing.md,
              NilaSpacing.lg,
              MediaQuery.of(sheetContext).viewInsets.bottom + NilaSpacing.lg,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Text(
                    'Link Messaging App',
                    style: NilaTextStyles.sectionTitle,
                  ),
                  const SizedBox(height: NilaSpacing.xs),
                   Text(
                    'Select an app to connect for scheduled messages.',
                    style: NilaTextStyles.caption,
                  ),
                  const SizedBox(height: NilaSpacing.md),
                  ...ScheduledMessageService.availableAppCatalog.map((app) {
                    final alreadyLinked = _linkedApps.any(
                      (linked) => linked.id == app.id,
                    );
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        _iconForApp(app.id),
                        color: NilaColors.primaryBlue,
                      ),
                      title: Text(
                        app.name,
                        style:  TextStyle(color: NilaColors.textPrimary),
                      ),
                      trailing: alreadyLinked
                          ?  Text(
                              'Linked',
                              style: TextStyle(
                                color: NilaColors.safetyGreen,
                                fontWeight: FontWeight.w600,
                              ),
                            )
                          : const Icon(Icons.add_circle_outline),
                      onTap: alreadyLinked
                          ? null
                          : () => Navigator.of(sheetContext).pop(app),
                    );
                  }),
                   Divider(color: NilaColors.surface),
                  const SizedBox(height: NilaSpacing.sm),
                   Text(
                    'Or link another app',
                    style: NilaTextStyles.caption,
                  ),
                  const SizedBox(height: NilaSpacing.sm),
                  TextField(
                    controller: customNameController,
                    style:  TextStyle(color: NilaColors.textPrimary),
                    decoration: InputDecoration(
                      labelText: 'App name',
                      filled: true,
                      fillColor: NilaColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          NilaSpacing.inputRadius,
                        ),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: NilaSpacing.sm),
                  TextField(
                    controller: customSchemeController,
                    style:  TextStyle(color: NilaColors.textPrimary),
                    decoration: InputDecoration(
                      labelText: 'App URL scheme (e.g., myapp://send)',
                      filled: true,
                      fillColor: NilaColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          NilaSpacing.inputRadius,
                        ),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: NilaSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      onPressed: () {
                        final name = customNameController.text.trim();
                        final scheme = customSchemeController.text.trim();
                        if (name.isEmpty) return;
                        Navigator.of(sheetContext).pop(
                          MessagingAppLink(
                            id: name.toLowerCase().replaceAll(' ', '_'),
                            name: name,
                            testUri: scheme,
                            supportsDirectMessage: scheme.isNotEmpty,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: NilaColors.primaryBlue,
                        foregroundColor: NilaColors.textPrimary,
                      ),
                      child: const Text('Connect App'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    customNameController.dispose();
    customSchemeController.dispose();

    if (selected == null || !mounted) return;

    final result = await _service.tryLinkApp(selected);
    if (!mounted) return;

    if (!result.success) {
      setState(() {
        _appWarning = result.warningMessage;
      });
      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            backgroundColor: NilaColors.surfaceElevated,
            title: Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.amberAccent,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Cannot connect ${selected.name}',
                    style:  TextStyle(color: NilaColors.textPrimary),
                  ),
                ),
              ],
            ),
            content: Text(
              result.warningMessage ??
                  "We can't provide the service with ${selected.name}.",
              style: NilaTextStyles.body,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('OK'),
              ),
            ],
          );
        },
      );
      return;
    }

    setState(() {
      _appWarning = null;
      _selectedAppIds.add(selected.id);
    });
    await _loadData();
  }

  Future<void> _schedule() async {
    FocusScope.of(context).unfocus();
    final message = _messageController.text.trim();
    if (message.isEmpty) {
      setState(() {
        _formError = 'Please enter a message to schedule.';
      });
      return;
    }

    setState(() {
      _formError = null;
    });

    await _service.addScheduledMessage(
      recipientName: _recipientController.text,
      message: message,
      targetAppIds: _selectedAppIds.toList(),
      scheduledAt: _scheduledAt,
    );

    _recipientController.clear();
    _messageController.clear();
    await _loadData();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Message scheduled.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  IconData _iconForApp(String id) {
    return switch (id) {
      'whatsapp' => Icons.chat_outlined,
      'sms' => Icons.sms_outlined,
      'telegram' => Icons.send_outlined,
      'instagram' => Icons.camera_alt_outlined,
      'snapchat' => Icons.bolt_outlined,
      _ => Icons.apps_outlined,
    };
  }

  String _formatDate(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/$m/${dt.year}';
  }

  String _formatTime(DateTime dt) {
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final min = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$min $period';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NilaColors.background,
      appBar: AppBar(
        title: const Text(
          'Schedule Message',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: NilaColors.background,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(NilaSpacing.md),
              children: [
                // Linked Apps Section
                Container(
                  padding: const EdgeInsets.all(NilaSpacing.md),
                  decoration: BoxDecoration(
                    color: NilaColors.surface,
                    borderRadius: BorderRadius.circular(NilaSpacing.cardRadius),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                           Expanded(
                            child: Text(
                              'Linked Apps',
                              style: NilaTextStyles.sectionTitle,
                            ),
                          ),
                          FilledButton.icon(
                            onPressed: _openAddAppSheet,
                            style: FilledButton.styleFrom(
                              backgroundColor: NilaColors.primaryBlue,
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('Add App'),
                          ),
                        ],
                      ),
                      const SizedBox(height: NilaSpacing.sm),
                      if (_linkedApps.isEmpty)
                         Text(
                          'No apps linked yet. Tap Add App to connect WhatsApp, SMS, or other supported apps.',
                          style: NilaTextStyles.caption,
                        )
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: _linkedApps.map((app) {
                            final selected = _selectedAppIds.contains(app.id);
                            return InputChip(
                              avatar: Icon(
                                _iconForApp(app.id),
                                size: 16,
                                color: selected
                                    ? NilaColors.textPrimary
                                    : NilaColors.blueSoft,
                              ),
                              label: Text(app.name),
                              selected: selected,
                              onSelected: (value) {
                                setState(() {
                                  if (value) {
                                    _selectedAppIds.add(app.id);
                                  } else {
                                    _selectedAppIds.remove(app.id);
                                  }
                                });
                              },
                              onDeleted: () async {
                                await _service.unlinkApp(app.id);
                                await _loadData();
                              },
                            );
                          }).toList(),
                        ),
                      if (_appWarning != null) ...[
                        const SizedBox(height: NilaSpacing.sm),
                        Container(
                          padding: const EdgeInsets.all(NilaSpacing.sm),
                          decoration: BoxDecoration(
                            color: Colors.amberAccent.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.amberAccent.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.warning_amber_rounded,
                                color: Colors.amberAccent,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _appWarning!,
                                  style: const TextStyle(
                                    color: Colors.amberAccent,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: NilaSpacing.md),

                // Message Composer + Occasion Templates
                Container(
                  padding: const EdgeInsets.all(NilaSpacing.md),
                  decoration: BoxDecoration(
                    color: NilaColors.surface,
                    borderRadius: BorderRadius.circular(NilaSpacing.cardRadius),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                       Text(
                        'Occasion Templates',
                        style: NilaTextStyles.sectionTitle,
                      ),
                      const SizedBox(height: 4),
                       Text(
                        'Tap a template to prefill the message without the placeholder name.',
                        style: NilaTextStyles.caption,
                      ),
                      const SizedBox(height: NilaSpacing.sm),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: ScheduledMessageService.occasionTemplates
                            .map(
                              (template) => ActionChip(
                                label: Text(template.referenceLabel),
                                onPressed: () => _applyTemplate(template),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: NilaSpacing.md),
                      TextField(
                        controller: _recipientController,
                        style:  TextStyle(color: NilaColors.textPrimary),
                        decoration: InputDecoration(
                          labelText: 'Recipient name (optional)',
                          filled: true,
                          fillColor: NilaColors.surfaceElevated,
                          prefixIcon: const Icon(Icons.person_outline),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              NilaSpacing.inputRadius,
                            ),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: NilaSpacing.md),
                      TextField(
                        controller: _messageController,
                        maxLines: 3,
                        style:  TextStyle(color: NilaColors.textPrimary),
                        decoration: InputDecoration(
                          labelText: 'Message',
                          hintText: 'Type or tap an occasion template above...',
                          filled: true,
                          fillColor: NilaColors.surfaceElevated,
                          prefixIcon: const Icon(Icons.message_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              NilaSpacing.inputRadius,
                            ),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: NilaSpacing.md),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: _scheduledAt,
                                  firstDate: DateTime.now(),
                                  lastDate: DateTime.now().add(
                                    const Duration(days: 365 * 5),
                                  ),
                                );
                                if (date != null) {
                                  setState(() {
                                    _scheduledAt = DateTime(
                                      date.year,
                                      date.month,
                                      date.day,
                                      _scheduledAt.hour,
                                      _scheduledAt.minute,
                                    );
                                  });
                                }
                              },
                              icon: const Icon(Icons.calendar_today, size: 16),
                              label: Text(_formatDate(_scheduledAt)),
                            ),
                          ),
                          const SizedBox(width: NilaSpacing.sm),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                final time = await showTimePicker(
                                  context: context,
                                  initialTime: TimeOfDay.fromDateTime(
                                    _scheduledAt,
                                  ),
                                );
                                if (time != null) {
                                  setState(() {
                                    _scheduledAt = DateTime(
                                      _scheduledAt.year,
                                      _scheduledAt.month,
                                      _scheduledAt.day,
                                      time.hour,
                                      time.minute,
                                    );
                                  });
                                }
                              },
                              icon: const Icon(Icons.schedule, size: 16),
                              label: Text(_formatTime(_scheduledAt)),
                            ),
                          ),
                        ],
                      ),
                      if (_formError != null) ...[
                        const SizedBox(height: NilaSpacing.sm),
                        Text(
                          _formError!,
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontSize: 13,
                          ),
                        ),
                      ],
                      const SizedBox(height: NilaSpacing.md),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: _schedule,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: NilaColors.primaryBlue,
                            foregroundColor: NilaColors.textPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                NilaSpacing.buttonRadius,
                              ),
                            ),
                          ),
                          icon: const Icon(Icons.schedule_send_outlined),
                          label:  Text(
                            'Schedule Message',
                            style: NilaTextStyles.button,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: NilaSpacing.lg),

                 Text(
                  'Scheduled Messages',
                  style: NilaTextStyles.sectionTitle,
                ),
                const SizedBox(height: NilaSpacing.sm),

                if (_messages.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(NilaSpacing.lg),
                    decoration: BoxDecoration(
                      color: NilaColors.surface,
                      borderRadius: BorderRadius.circular(
                        NilaSpacing.cardRadius,
                      ),
                    ),
                    child:  Text(
                      'No scheduled messages yet.',
                      style: NilaTextStyles.caption,
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  ..._messages.map((item) {
                    final targetNames = item.targetAppIds
                        .map((id) {
                          final match = _linkedApps.where((a) => a.id == id);
                          return match.isNotEmpty ? match.first.name : id;
                        })
                        .join(', ');

                    return Container(
                      margin: const EdgeInsets.only(bottom: NilaSpacing.sm),
                      padding: const EdgeInsets.all(NilaSpacing.md),
                      decoration: BoxDecoration(
                        color: NilaColors.surface,
                        borderRadius: BorderRadius.circular(
                          NilaSpacing.cardRadius,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.recipientName.isEmpty
                                      ? 'Scheduled Message'
                                      : 'To: ${item.recipientName}',
                                  style:  TextStyle(
                                    color: NilaColors.textPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () async {
                                  await _service
                                      .deleteScheduledMessage(item.id);
                                  await _loadData();
                                },
                                icon:  Icon(
                                  Icons.delete_outline,
                                  color: NilaColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          Text(item.message, style: NilaTextStyles.body),
                          const SizedBox(height: 6),
                          Text(
                            '${_formatDate(item.scheduledAt)} • ${_formatTime(item.scheduledAt)}'
                            '${targetNames.isNotEmpty ? ' • via $targetNames' : ''}',
                            style: NilaTextStyles.caption.copyWith(
                              color: NilaColors.blueSoft,
                            ),
                          ),
                          if (item.targetAppIds.isNotEmpty) ...[
                            const SizedBox(height: NilaSpacing.sm),
                            Wrap(
                              spacing: 8,
                              children: item.targetAppIds.map((appId) {
                                final match =
                                    _linkedApps.where((a) => a.id == appId);
                                if (match.isEmpty) {
                                  return const SizedBox.shrink();
                                }
                                final app = match.first;
                                return ActionChip(
                                  avatar: Icon(_iconForApp(app.id), size: 16),
                                  label: Text('Send via ${app.name}'),
                                  onPressed: () async {
                                    await _service.launchInApp(app, item);
                                    await _service.markAsSent(item.id);
                                    await _loadData();
                                  },
                                );
                              }).toList(),
                            ),
                          ],
                        ],
                      ),
                    );
                  }),
              ],
            ),
    );
  }
}
