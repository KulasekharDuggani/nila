import 'package:flutter/material.dart';

import '../../app/theme/nila_colors.dart';
import '../../app/theme/nila_spacing.dart';
import '../../app/theme/nila_text_style.dart';
import 'models/reminder.dart';
import 'services/reminder_service.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  final ReminderService _service = ReminderService();

  List<NilaReminder> _reminders = const [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReminders();
  }

  Future<void> _loadReminders() async {
    final reminders = await _service.getReminders();
    if (!mounted) return;
    setState(() {
      _reminders = reminders;
      _isLoading = false;
    });
  }

  Future<void> _createReminder() async {
    final titleController = TextEditingController();
    final notesController = TextEditingController();
    DateTime scheduledAt = DateTime.now().add(const Duration(hours: 1));
    String? formError;

    final created = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: NilaColors.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  NilaSpacing.lg,
                  NilaSpacing.md,
                  NilaSpacing.lg,
                  MediaQuery.of(context).viewInsets.bottom + NilaSpacing.lg,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                     Text(
                      'New Reminder',
                      style: NilaTextStyles.sectionTitle,
                    ),
                    const SizedBox(height: NilaSpacing.md),
                    TextField(
                      controller: titleController,
                      autofocus: true,
                      textCapitalization: TextCapitalization.sentences,
                      style:  TextStyle(color: NilaColors.textPrimary),
                      decoration: InputDecoration(
                        labelText: 'What should NILA remind you?',
                        filled: true,
                        fillColor: NilaColors.surface,
                        prefixIcon: const Icon(Icons.alarm_outlined),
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
                      controller: notesController,
                      maxLines: 2,
                      textCapitalization: TextCapitalization.sentences,
                      style:  TextStyle(color: NilaColors.textPrimary),
                      decoration: InputDecoration(
                        labelText: 'Notes (optional)',
                        filled: true,
                        fillColor: NilaColors.surface,
                        prefixIcon: const Icon(Icons.notes_outlined),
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
                                initialDate: scheduledAt,
                                firstDate: DateTime.now(),
                                lastDate: DateTime.now().add(
                                  const Duration(days: 365 * 5),
                                ),
                              );
                              if (date != null) {
                                setSheetState(() {
                                  scheduledAt = DateTime(
                                    date.year,
                                    date.month,
                                    date.day,
                                    scheduledAt.hour,
                                    scheduledAt.minute,
                                  );
                                });
                              }
                            },
                            icon: const Icon(Icons.calendar_today, size: 16),
                            label: Text(_formatDate(scheduledAt)),
                          ),
                        ),
                        const SizedBox(width: NilaSpacing.sm),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final time = await showTimePicker(
                                context: context,
                                initialTime: TimeOfDay.fromDateTime(
                                  scheduledAt,
                                ),
                              );
                              if (time != null) {
                                setSheetState(() {
                                  scheduledAt = DateTime(
                                    scheduledAt.year,
                                    scheduledAt.month,
                                    scheduledAt.day,
                                    time.hour,
                                    time.minute,
                                  );
                                });
                              }
                            },
                            icon: const Icon(Icons.schedule, size: 16),
                            label: Text(_formatTime(scheduledAt)),
                          ),
                        ),
                      ],
                    ),
                    if (formError != null) ...[
                      const SizedBox(height: NilaSpacing.sm),
                      Text(
                        formError!,
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontSize: 13,
                        ),
                      ),
                    ],
                    const SizedBox(height: NilaSpacing.lg),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          if (titleController.text.trim().isEmpty) {
                            setSheetState(() {
                              formError = 'Please enter a reminder title.';
                            });
                            return;
                          }
                          Navigator.of(sheetContext).pop(true);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: NilaColors.primaryBlue,
                          foregroundColor: NilaColors.textPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              NilaSpacing.buttonRadius,
                            ),
                          ),
                        ),
                        child:  Text(
                          'Save Reminder',
                          style: NilaTextStyles.button,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (created == true) {
      await _service.addReminder(
        title: titleController.text,
        notes: notesController.text,
        scheduledAt: scheduledAt,
      );
      await _loadReminders();
    }

    titleController.dispose();
    notesController.dispose();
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
          'Reminders',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: NilaColors.background,
      ),
      floatingActionButton: _reminders.isEmpty
          ? null
          : FloatingActionButton(
              onPressed: _createReminder,
              backgroundColor: NilaColors.primaryBlue,
              foregroundColor: Colors.white,
              child: const Icon(Icons.add),
            ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _reminders.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(NilaSpacing.lg),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(NilaSpacing.xl),
                      decoration: BoxDecoration(
                        color: NilaColors.surface,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                           Icon(
                            Icons.alarm_outlined,
                            size: 56,
                            color: NilaColors.primaryBlue,
                          ),
                          const SizedBox(height: NilaSpacing.md),
                           Text(
                            'No reminders yet',
                            style: NilaTextStyles.sectionTitle,
                          ),
                          const SizedBox(height: NilaSpacing.xs),
                           Text(
                            'Add a reminder and NILA will notify you on time.',
                            style: NilaTextStyles.caption,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: NilaSpacing.lg),
                          FilledButton.icon(
                            onPressed: _createReminder,
                            style: FilledButton.styleFrom(
                              backgroundColor: NilaColors.primaryBlue,
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.add),
                            label: const Text('Add reminder'),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    NilaSpacing.md,
                    NilaSpacing.sm,
                    NilaSpacing.md,
                    88,
                  ),
                  itemCount: _reminders.length,
                  itemBuilder: (context, index) {
                    final reminder = _reminders[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: NilaSpacing.sm),
                      decoration: BoxDecoration(
                        color: NilaColors.surface,
                        borderRadius: BorderRadius.circular(
                          NilaSpacing.cardRadius,
                        ),
                      ),
                      child: ListTile(
                        leading: Checkbox(
                          value: reminder.isCompleted,
                          onChanged: (_) async {
                            await _service.toggleComplete(reminder.id);
                            await _loadReminders();
                          },
                        ),
                        title: Text(
                          reminder.title,
                          style: TextStyle(
                            color: NilaColors.textPrimary,
                            fontWeight: FontWeight.w600,
                            decoration: reminder.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (reminder.notes.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                reminder.notes,
                                style: NilaTextStyles.caption,
                              ),
                            ],
                            const SizedBox(height: 4),
                            Text(
                              '${_formatDate(reminder.scheduledAt)} • ${_formatTime(reminder.scheduledAt)}',
                              style: NilaTextStyles.caption.copyWith(
                                color: NilaColors.blueSoft,
                              ),
                            ),
                          ],
                        ),
                        trailing: IconButton(
                          onPressed: () async {
                            await _service.deleteReminder(reminder.id);
                            await _loadReminders();
                          },
                          icon:  Icon(
                            Icons.delete_outline,
                            color: NilaColors.textSecondary,
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
