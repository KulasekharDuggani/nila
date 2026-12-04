import 'package:flutter/material.dart';

import '../../app/theme/nila_colors.dart';
import '../../app/theme/nila_spacing.dart';
import '../../app/theme/nila_text_style.dart';
import 'models/dream.dart';
import 'services/dreams_service.dart';
import 'services/dream_collaboration_service.dart';
import '../social/models/nila_connection.dart';
import '../social/services/nila_connection_service.dart';
import '../social/services/nila_discovery_service.dart';
import '../social/models/nila_discovery_user.dart';
import 'models/dream_milestone.dart';
import 'services/dream_milestone_service.dart';
import 'models/dream_progress_note.dart';
import 'services/dream_progress_note_service.dart';

class DreamsScreen extends StatefulWidget {
  const DreamsScreen({super.key});

  @override
  State<DreamsScreen> createState() => _DreamsScreenState();
}

class _DreamsScreenState extends State<DreamsScreen> {
  final DreamService _dreamService = DreamService();

  List<Dream> _dreams = [];
  bool _isLoading = true;
  bool _showCompletedDreams = false;

  @override
  void initState() {
    super.initState();
    _loadDreams();
  }

  Future<void> _loadDreams() async {
    final dreams = await _dreamService.getDreams();

    if (!mounted) return;

    setState(() {
      _dreams = dreams;
      _isLoading = false;
    });
  }

  Future<void> _addDream() async {
    final result = await showDialog<_DreamFormResult>(
      context: context,
      builder: (_) => const _DreamFormDialog(),
    );

    if (result == null) return;

    await _dreamService.addDream(
      title: result.title,
      description: result.description,
      ownerUserId: '',
      targetMonth: result.targetMonth,
      targetYear: result.targetYear,
      targetDate: result.targetDate,
    );

    await _loadDreams();
  }

  Future<void> _editDream(Dream dream) async {
    final result = await showDialog<_DreamFormResult>(
      context: context,
      builder: (_) => _DreamFormDialog(
        initialTitle: dream.title,
        initialDescription: dream.description,
        initialTargetMonth: dream.targetMonth,
        initialTargetYear: dream.targetYear,
        initialTargetDate: dream.targetDate,
        isEditing: true,
      ),
    );

    if (result == null) return;

    await _dreamService.updateDream(
      id: dream.id,
      title: result.title,
      description: result.description,
      targetMonth: result.targetMonth,
      targetYear: result.targetYear,
      targetDate: result.targetDate,
    );

    await _loadDreams();
  }

  Future<void> _deleteDream(Dream dream) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete dream?'),
          content: Text(
            'Are you sure you want to delete "${dream.title}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) return;

    await _dreamService.deleteDream(dream.id);
    await _loadDreams();
  }

  void _showDreamActions(Dream dream) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: const Text('Edit dream'),
                  onTap: () {
                    Navigator.pop(context);
                    _editDream(dream);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.delete_outline),
                  title: const Text('Delete dream'),
                  onTap: () {
                    Navigator.pop(context);
                    _deleteDream(dream);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.close),
                  title: const Text('Cancel'),
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openDream(Dream dream) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _DreamDetailsScreen(dream: dream),
      ),
    );

    if (!mounted) return;

    await _loadDreams();
  }

  

  @override
  Widget build(BuildContext context) {
    final bool showFab = !_isLoading && _dreams.isNotEmpty;

    return Scaffold(
      backgroundColor: NilaColors.background,
      appBar: AppBar(
        title: const Text(
          'Dreams',
          style: TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: NilaColors.background,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh: _loadDreams,
              child: _buildBody(),
            ),
      floatingActionButton: showFab
          ? FloatingActionButton(
              onPressed: _addDream,
              backgroundColor: NilaColors.primaryBlue,
              foregroundColor: Colors.white,
              tooltip: 'Add dream',
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildBody() {
    final visibleDreams = _dreams.where((dream) {
      return _showCompletedDreams
          ? dream.isCompleted
          : !dream.isCompleted;
    }).toList();

    return ListView(
      physics: const ClampingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        10,
        10,
        10,
        _dreams.isEmpty ? 16 : 88,
      ),
      children: [
        _buildIntro(),

        const SizedBox(height: NilaSpacing.md),

        // Active / Completed switch
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: NilaColors.surface,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _showCompletedDreams = false;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: !_showCompletedDreams
                          ? NilaColors.primaryBlue
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Active',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: !_showCompletedDreams
                            ? NilaColors.textPrimary
                            : NilaColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _showCompletedDreams = true;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: _showCompletedDreams
                          ? NilaColors.primaryBlue
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Completed',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: _showCompletedDreams
                            ? NilaColors.textPrimary
                            : NilaColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: NilaSpacing.lg),

        if (visibleDreams.isEmpty)
          _showCompletedDreams
              ? _buildArchiveEmptyState()
              : _buildEmptyState()
        else
          ...visibleDreams.map(_buildDreamTile),
      ],
    );
  }

  Widget _buildIntro() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: NilaColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child:  Row(
        children: [
          Icon(
            Icons.nightlight_round,
            size: 34,
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your dreams',
                  style: NilaTextStyles.sectionTitle,
                ),
                SizedBox(height: 4),
                Text(
                  'Keep a private record of the dreams you remember.',
                  style: NilaTextStyles.caption,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDreamTile(Dream dream) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: NilaColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 7,
        ),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.nightlight_round,
            size: 27,
          ),
        ),
        title: Text(
          dream.title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                dream.description,
                style: NilaTextStyles.caption.copyWith(fontSize: 14),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 5),
              Text(
                _formatDate(dream.createdAt),
                style: NilaTextStyles.caption.copyWith(fontSize: 12),
              ),
            ],
          ),
        ),
        onTap: () => _openDream(dream),
        onLongPress: () => _showDreamActions(dream),
      ),
    );
  }

  Widget _buildArchiveEmptyState() {
    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: NilaColors.surface,
        borderRadius: BorderRadius.circular(
          NilaSpacing.cardRadius,
        ),
      ),
      child: Column(
        children: [
          Icon(
            _showCompletedDreams
                ? Icons.emoji_events_outlined
                : Icons.auto_awesome_outlined,
            size: 42,
            color: NilaColors.textMuted,
          ),
          const SizedBox(height: 14),
          Text(
            _showCompletedDreams
                ? 'No completed dreams yet'
                : 'No active dreams',
            textAlign: TextAlign.center,
            style:  TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: NilaColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _showCompletedDreams
                ? 'Dreams you complete will appear here.'
                : 'Create a dream and start your journey.',
            textAlign: TextAlign.center,
            style: NilaTextStyles.caption,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 36, 24, 36),
      decoration: BoxDecoration(
        color: NilaColors.surface,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
           Icon(
            Icons.nightlight_round,
            size: 56,
            color: NilaColors.primaryBlue,
          ),
          const SizedBox(height: 16),
           Text(
            'No dreams yet',
            style: NilaTextStyles.sectionTitle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
           Text(
            'When you remember a dream, save it here.',
            style: NilaTextStyles.caption,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _addDream,
            style: FilledButton.styleFrom(
              backgroundColor: NilaColors.primaryBlue,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.add),
            label: const Text('Add dream'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();

    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final year = local.year;

    return '$day/$month/$year';
  }
}

class _DreamFormResult {
  final String title;
  final String description;
  final int targetMonth;
  final int targetYear;
  final DateTime? targetDate;

  const _DreamFormResult({
    required this.title,
    required this.description,
    required this.targetMonth,
    required this.targetYear,
    required this.targetDate,
  });
}

class _DreamFormDialog extends StatefulWidget {
  final String? initialTitle;
  final String? initialDescription;
  final int? initialTargetMonth;
  final int? initialTargetYear;
  final DateTime? initialTargetDate;
  final bool isEditing;

  const _DreamFormDialog({
    this.initialTitle,
    this.initialDescription,
    this.initialTargetMonth,
    this.initialTargetYear,
    this.initialTargetDate,
    this.isEditing = false,
  });

  @override
  State<_DreamFormDialog> createState() => _DreamFormDialogState();
}

class _DreamFormDialogState extends State<_DreamFormDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  late int _targetMonth;
  late int _targetYear;
  DateTime? _targetDate;

  static const List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();

    _titleController = TextEditingController(
      text: widget.initialTitle ?? '',
    );

    _descriptionController = TextEditingController(
      text: widget.initialDescription ?? '',
    );

    _targetMonth = widget.initialTargetMonth ?? now.month;
    _targetYear = widget.initialTargetYear ?? now.year;
    _targetDate = widget.initialTargetDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectExactDate() async {
    final now = DateTime.now();

    final initialDate = _targetDate ??
        DateTime(
          _targetYear,
          _targetMonth,
          1,
        );

    final firstDate = DateTime(now.year, now.month, now.day);

    final safeInitialDate =
        initialDate.isBefore(firstDate) ? firstDate : initialDate;

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: safeInitialDate,
      firstDate: firstDate,
      lastDate: DateTime(now.year + 10, 12, 31),
    );

    if (selectedDate == null) return;

    setState(() {
      _targetDate = selectedDate;
      _targetMonth = selectedDate.month;
      _targetYear = selectedDate.year;
    });
  }

  void _clearExactDate() {
    setState(() {
      _targetDate = null;
    });
  }

  void _submit() {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();

    if (title.isEmpty || description.isEmpty) {
      return;
    }

    Navigator.pop(
      context,
      _DreamFormResult(
        title: title,
        description: description,
        targetMonth: _targetMonth,
        targetYear: _targetYear,
        targetDate: _targetDate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentYear = DateTime.now().year;

    return AlertDialog(
      title: Text(
        widget.isEditing ? 'Edit dream' : 'Add dream',
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'Give your dream a title',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descriptionController,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: 'Dream',
                hintText: 'Write what you remember...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Target',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Choose when you want to achieve this dream.',
              style: NilaTextStyles.caption,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: _targetMonth,
                    decoration: const InputDecoration(
                      labelText: 'Month',
                    ),
                    items: List.generate(
                      12,
                      (index) {
                        final month = index + 1;

                        return DropdownMenuItem<int>(
                          value: month,
                          child: Text(_months[index]),
                        );
                      },
                    ),
                    onChanged: (value) {
                      if (value == null) return;

                      setState(() {
                        _targetMonth = value;

                        if (_targetDate != null &&
                            _targetDate!.month != value) {
                          _targetDate = null;
                        }
                      });
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: _targetYear,
                    decoration: const InputDecoration(
                      labelText: 'Year',
                    ),
                    items: List.generate(
                      11,
                      (index) {
                        final year = currentYear + index;

                        return DropdownMenuItem<int>(
                          value: year,
                          child: Text(year.toString()),
                        );
                      },
                    ),
                    onChanged: (value) {
                      if (value == null) return;

                      setState(() {
                        _targetYear = value;

                        if (_targetDate != null &&
                            _targetDate!.year != value) {
                          _targetDate = null;
                        }
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: _selectExactDate,
              icon: const Icon(Icons.calendar_month_outlined),
              label: Text(
                _targetDate == null
                    ? 'Choose exact date (optional)'
                    : 'Exact date: ${_formatDate(_targetDate!)}',
              ),
            ),
            if (_targetDate != null) ...[
              const SizedBox(height: 6),
              TextButton(
                onPressed: _clearExactDate,
                child: const Text('Remove exact date'),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(
            widget.isEditing ? 'Update' : 'Save',
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();

    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final year = local.year;

    return '$day/$month/$year';
  }
}

class _DreamDetailsScreen extends StatefulWidget {
  final Dream dream;

  const _DreamDetailsScreen({
    required this.dream,
  });

  @override
  State<_DreamDetailsScreen> createState() => _DreamDetailsScreenState();
}

class _DreamDetailsScreenState extends State<_DreamDetailsScreen> {
  final DreamService _dreamService = DreamService();
  final NilaConnectionService _connectionService =
      NilaConnectionService();
  final DreamCollaborationService _collaborationService =
      DreamCollaborationService();
  final NilaDiscoveryService _discoveryService =
      NilaDiscoveryService();

  final DreamMilestoneService _milestoneService =
      DreamMilestoneService();
  
  final DreamProgressNoteService _progressNoteService =
      DreamProgressNoteService();

  List<DreamProgressNote> _progressNotes = [];
  bool _isLoadingProgressNotes = true;

  
    

  Map<String, NilaDiscoveryUser> _collaboratorProfiles = {};

  List<DreamMilestone> _milestones = [];
  bool _isLoadingMilestones = true;

  

  late Dream _dream;

  List<NilaConnection> _acceptedConnections = [];
  bool _isLoadingConnections = true;

  @override
  void initState() {
    super.initState();

    _dream = widget.dream;
    _loadAcceptedConnections();
    _loadCollaboratorProfiles();
    _loadMilestones();
    _loadProgressNotes();
  }

  Future<void> _loadProgressNotes() async {
    final notes = await _progressNoteService.getNotesForDream(
      _dream.id,
    );

    if (!mounted) return;

    setState(() {
      _progressNotes = notes;
      _isLoadingProgressNotes = false;
    });
  }

  Future<void> _reopenDream() async {
    final shouldReopen = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Reopen Dream?'),
          content: const Text(
            'This Dream will move back to Active Dreams '
            'so you can continue working on it.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Reopen'),
            ),
          ],
        );
      },
    );

    if (shouldReopen != true) return;

    try {
      final updatedDream =
          await _dreamService.updateCompletionStatus(
        dreamId: _dream.id,
        isCompleted: false,
      );

      if (!mounted) return;

      setState(() {
        _dream = updatedDream;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Dream reopened'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not reopen dream: $error',
          ),
        ),
      );
    }
  }

  Widget _buildCompletionCard() {
    if (!_dream.isCompleted) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: NilaColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: NilaColors.safetyGreen,
          width: 1,
        ),
      ),
      child: Row(
        children: [
           Icon(
            Icons.check_circle,
            color: NilaColors.safetyGreen,
            size: 26,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                 Text(
                  'Dream Completed',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: NilaColors.textPrimary,
                  ),
                ),
                if (_dream.completedAt != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    'Completed ${_formatMilestoneDate(_dream.completedAt!)}',
                    style: NilaTextStyles.caption,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _editMilestone(
    DreamMilestone milestone,
  ) async {
    final titleController = TextEditingController(
      text: milestone.title,
    );

    final descriptionController =
        TextEditingController(
      text: milestone.description,
    );

    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit milestone'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Milestone',
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (titleController.text.trim().isEmpty) {
                  return;
                }

                Navigator.pop(context, true);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (shouldSave != true) {
      titleController.dispose();
      descriptionController.dispose();
      return;
    }

    final updated =
        await _milestoneService.updateMilestone(
      milestoneId: milestone.id,
      title: titleController.text,
      description: descriptionController.text,
    );

    titleController.dispose();
    descriptionController.dispose();

    if (!mounted) return;

    setState(() {
      final index = _milestones.indexWhere(
        (item) => item.id == updated.id,
      );

      if (index != -1) {
        _milestones[index] = updated;
      }
    });
  }

  String _formatMilestoneDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();

    final hour = date.hour == 0
        ? 12
        : date.hour > 12
            ? date.hour - 12
            : date.hour;

    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '$day/$month/$year • $hour:$minute $period';
  }

  Future<void> _deleteMilestone(
    DreamMilestone milestone,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete milestone?'),
          content: Text(
            'Delete "${milestone.title}"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) return;

    await _milestoneService.deleteMilestone(
      milestone.id,
    );

    if (!mounted) return;

    setState(() {
      _milestones.removeWhere(
        (item) => item.id == milestone.id,
      );
    });
  }

  Widget _buildMilestonesSection() {
    final completedCount =
        _milestones.where((milestone) => milestone.isCompleted).length;

    final totalCount = _milestones.length;

    final progress =
        totalCount == 0 ? 0.0 : completedCount / totalCount;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: NilaColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
               Expanded(
                child: Text(
                  'Milestones',
                  style: NilaTextStyles.sectionTitle,
                ),
              ),
              IconButton(
                onPressed: _showAddMilestoneDialog,
                tooltip: 'Add milestone',
                icon: const Icon(
                  Icons.add_task_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_isLoadingMilestones)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_milestones.isEmpty)
             Text(
              'No milestones yet.',
              style: NilaTextStyles.caption,
            )
          else ...[
            Text(
              '$completedCount of $totalCount completed',
              style: NilaTextStyles.caption,
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              borderRadius: BorderRadius.circular(10),
            ),
            const SizedBox(height: 12),
            ..._milestones.map(_buildMilestoneTile),
          ],
        ],
      ),
    );
  }

  Widget _buildMilestoneTile(
    DreamMilestone milestone,
  ) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Checkbox(
        value: milestone.isCompleted,
        onChanged: (value) {
          if (value == null) return;

          _toggleMilestone(
            milestone,
            value,
          );
        },
      ),
      title: Text(
        milestone.title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          decoration: milestone.isCompleted
              ? TextDecoration.lineThrough
              : null,
        ),
      ),
      subtitle: milestone.description.isEmpty
          ? null
          : Text(
              milestone.description,
            ),
      onLongPress: () {
        _showMilestoneActions(milestone);
      },
    );
  }

  void _showMilestoneActions(
    DreamMilestone milestone,
  ) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(
              bottom: 12,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.edit_outlined,
                  ),
                  title: const Text(
                    'Edit milestone',
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _editMilestone(milestone);
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.delete_outline,
                  ),
                  title: const Text(
                    'Delete milestone',
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _deleteMilestone(milestone);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.close),
                  title: const Text('Cancel'),
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _loadMilestones() async {
    final milestones =
        await _milestoneService.getMilestones(_dream.id);

    if (!mounted) return;

    setState(() {
      _milestones = milestones;
      _isLoadingMilestones = false;
    });
  }

  Future<void> _toggleMilestone(
    DreamMilestone milestone,
    bool isCompleted,
  ) async {
    try {
      final updatedMilestone =
          await _milestoneService.setCompleted(
        milestoneId: milestone.id,
        isCompleted: isCompleted,
      );

      setState(() {
        final index = _milestones.indexWhere(
          (item) => item.id == updatedMilestone.id,
        );

        if (index != -1) {
          _milestones[index] = updatedMilestone;
        }
      });

      await _updateDreamCompletionStatus();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not update milestone: $error',
          ),
        ),
      );
    }
  }

  Future<void> _updateDreamCompletionStatus() async {
    if (_milestones.isEmpty) {
      return;
    }

    final allCompleted = _milestones.every(
      (milestone) => milestone.isCompleted,
    );

    final shouldBeCompleted = allCompleted;

    if (_dream.isCompleted == shouldBeCompleted) {
      return;
    }

    final updatedDream =
        await _dreamService.updateCompletionStatus(
      dreamId: _dream.id,
      isCompleted: shouldBeCompleted,
    );

    if (!mounted) return;

    setState(() {
      _dream = updatedDream;
    });
  }

  Future<void> _showAddMilestoneDialog() async {
    final titleController = TextEditingController();
    final descriptionController =
        TextEditingController();

    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add milestone'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Milestone',
                  hintText: 'What do you want to complete?',
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Optional details',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (titleController.text.trim().isEmpty) {
                  return;
                }

                Navigator.pop(context, true);
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );

    if (shouldSave != true) {
      titleController.dispose();
      descriptionController.dispose();
      return;
    }

    final milestone =
        await _milestoneService.addMilestone(
      dreamId: _dream.id,
      title: titleController.text,
      description: descriptionController.text,
    );

    titleController.dispose();
    descriptionController.dispose();

    if (!mounted) return;

    setState(() {
      _milestones.add(milestone);
    });
  }

  Future<void> _loadCollaboratorProfiles() async {
    final profiles = <String, NilaDiscoveryUser>{};

    for (final userId in _dream.collaboratorUserIds) {
      final profile = await _discoveryService.getUserById(userId);

      if (profile != null) {
        profiles[userId] = profile;
      }
    }

    if (!mounted) return;

    setState(() {
      _collaboratorProfiles = profiles;
    });
  }

  Future<void> _loadAcceptedConnections() async {
    final connections = await _connectionService.getConnections();

    if (!mounted) return;

    setState(() {
      _acceptedConnections = connections
          .where(
            (connection) =>
                connection.status == NilaConnectionStatus.accepted,
          )
          .toList();

      _isLoadingConnections = false;
    });
  }

  String _otherUserId(NilaConnection connection) {
    // The current local prototype does not yet have a fully
    // account-aware Dream owner, so use the recipient as the
    // collaborator identity for the local connection flow.
    return connection.recipientUserId;
  }

  Future<void> _addCollaborator() async {
    if (_isLoadingConnections) return;

    final availableConnections = _acceptedConnections
        .where(
          (connection) =>
              !_dream.collaboratorUserIds.contains(
                _otherUserId(connection),
              ),
        )
        .toList();

    if (availableConnections.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No available connections to add.'),
        ),
      );
      return;
    }

    final selectedConnection =
        await showModalBottomSheet<NilaConnection>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Text(
                  'Add collaborator',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              ...availableConnections.map(
                (connection) {
                  final userId = _otherUserId(connection);
                  final profile = _collaboratorProfiles[userId];

                  return ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.person_outline),
                    ),
                    title: Text(
                      profile?.displayName ?? userId,
                    ),
                    subtitle: Text(
                      profile != null
                          ? '@${profile.username}'
                          : 'NILA connection',
                    ),
                    onTap: () {
                      Navigator.pop(
                        context,
                        connection,
                      );
                    },
                  );
                },
              ),
            ],
          ),
        );
      },
    );

    if (selectedConnection == null) return;

    final collaboratorUserId =
        _otherUserId(selectedConnection);

    final updatedIds =
        _collaborationService.addCollaborator(
      dream: _dream,
      collaboratorUserId: collaboratorUserId,
    );

    if (updatedIds.length ==
        _dream.collaboratorUserIds.length) {
      return;
    }

    final updatedDream = _dream.copyWith(
      collaboratorUserIds: updatedIds,
      modifiedAt: DateTime.now(),
    );

    // Persist the collaboration through DreamService.
    await _dreamService.addCollaborator(
      dreamId: _dream.id,
      collaboratorUserId: collaboratorUserId,
    );

    if (!mounted) return;

    setState(() {
      _dream = updatedDream;
    });
  }

  Future<void> _removeCollaborator(
    String collaboratorUserId,
  ) async {
    final shouldRemove = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Remove collaborator?'),
          content: Text(
            'Remove $collaboratorUserId from this dream?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );

    if (shouldRemove != true) return;

    await _dreamService.removeCollaborator(
      dreamId: _dream.id,
      collaboratorUserId: collaboratorUserId,
    );

    if (!mounted) return;

    setState(() {
      _dream = _dream.copyWith(
        collaboratorUserIds: _collaborationService
            .removeCollaborator(
          dream: _dream,
          collaboratorUserId: collaboratorUserId,
        ),
        modifiedAt: DateTime.now(),
      );
    });
  }


  Future<void> _addProgressNote() async {
    final controller = TextEditingController();

    final text = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Add Progress Note'),
          content: TextField(
            controller: controller,
            autofocus: true,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'What progress did you make?',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final value = controller.text.trim();

                if (value.isEmpty) return;

                Navigator.of(dialogContext).pop(value);
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );

    // Let the dialog finish leaving the widget tree before
    // disposing the controller.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.dispose();
    });

    if (text == null || text.trim().isEmpty) return;

    try {
      await _progressNoteService.addNote(
        dreamId: _dream.id,
        text: text,
      );

      await _loadProgressNotes();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Progress note added'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not add progress note: $error',
          ),
        ),
      );
    }
  }

  Future<void> _editProgressNote(
    DreamProgressNote note,
  ) async {
    final controller = TextEditingController(
      text: note.text,
    );

    final text = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Progress Note'),
          content: TextField(
            controller: controller,
            autofocus: true,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'Update your progress note',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final value = controller.text.trim();

                if (value.isEmpty) return;

                Navigator.of(dialogContext).pop(value);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    // Dispose after the dialog has completely left the tree.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.dispose();
    });

    if (text == null || text.trim().isEmpty) return;

    try {
      await _progressNoteService.updateNote(
        noteId: note.id,
        text: text,
      );

      await _loadProgressNotes();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Progress note updated'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not update progress note: $error',
          ),
        ),
      );
    }
  }

  Future<void> _deleteProgressNote(
    DreamProgressNote note,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Progress Note?'),
          content: const Text(
            'This progress note will be permanently deleted.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) return;

    try {
      await _progressNoteService.deleteNote(note.id);

      await _loadProgressNotes();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Progress note deleted')),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not delete progress note: $error'),
        ),
      );
    }
  }

  @override
    Widget build(BuildContext context) {
      final dream = _dream;

      return Scaffold(
        backgroundColor: NilaColors.background,
        appBar: AppBar(
        title: const Text('Dream'),
        backgroundColor: NilaColors.background,
        elevation: 0,
        actions: [
          if (dream.isCompleted)
            IconButton(
              onPressed: _reopenDream,
              tooltip: 'Reopen dream',
              icon: const Icon(
                Icons.restart_alt,
              ),
            ),
        ],
      ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 40),
          children: [
            Text(
              dream.title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Created ${_formatDate(dream.createdAt)}',
              style: NilaTextStyles.caption.copyWith(fontSize: 13),
            ),
            const SizedBox(height: 6),
            Text(
              'Target: ${_monthName(dream.targetMonth)} ${dream.targetYear}',
              style: NilaTextStyles.caption.copyWith(fontSize: 13),
            ),
            if (dream.targetDate != null) ...[
              const SizedBox(height: 3),
              Text(
                'Exact date: ${_formatDate(dream.targetDate!)}',
                style: NilaTextStyles.caption.copyWith(fontSize: 13),
              ),
            ],
            if (dream.modifiedAt != dream.createdAt) ...[
              const SizedBox(height: 3),
              Text(
                'Modified ${_formatDate(dream.modifiedAt)}',
                style: NilaTextStyles.caption.copyWith(fontSize: 13),
              ),
            ],

            const SizedBox(height: 24),

            // Dream completion status.
            _buildCompletionCard(),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: NilaColors.surface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                dream.description,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
            ),

            const SizedBox(height: 24),
            _buildMilestonesSection(),
            _buildProgressHistorySection(),
            _buildProgressNotesSection(),
            const SizedBox(height: 24),
            _buildCollaboratorsSection(),
          ],
        ),
      );
    }

  Widget _buildProgressHistorySection() {
    final completedMilestones = _milestones
        .where((milestone) =>
            milestone.isCompleted &&
            milestone.completedAt != null)
        .toList()
      ..sort((a, b) =>
          b.completedAt!.compareTo(a.completedAt!));

    if (completedMilestones.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        const Text(
          'Progress History',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        ...completedMilestones.map(
          (milestone) => ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(
              Icons.check_circle_outline,
            ),
            title: Text(milestone.title),
            subtitle: Text(
              'Completed ${_formatMilestoneDate(
                milestone.completedAt!,
              )}',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCollaboratorsSection() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: NilaColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
               Expanded(
                child: Text(
                  'Collaborators',
                  style: NilaTextStyles.sectionTitle,
                ),
              ),
              IconButton(
                onPressed: _addCollaborator,
                tooltip: 'Add collaborator',
                icon: const Icon(Icons.person_add_outlined),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (_dream.collaboratorUserIds.isEmpty)
             Text(
              'No collaborators yet.',
              style: NilaTextStyles.caption,
            )
          else
            ..._dream.collaboratorUserIds.map(
              (userId) {
                final profile = _collaboratorProfiles[userId];

                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    child: Icon(Icons.person_outline),
                  ),
                  title: Text(
                    profile?.displayName ?? userId,
                  ),
                  subtitle: Text(
                    profile != null
                        ? '@${profile.username}'
                        : 'NILA collaborator',
                  ),
                  trailing: IconButton(
                    onPressed: () => _removeCollaborator(userId),
                    tooltip: 'Remove collaborator',
                    icon: const Icon(
                      Icons.remove_circle_outline,
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  String _monthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    if (month < 1 || month > 12) {
      return 'Unknown';
    }

    return months[month - 1];
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();

    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final year = local.year;

    return '$day/$month/$year';
  }

  Widget _buildProgressNotesSection() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: NilaColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
               Icon(
                Icons.edit_note,
                color: NilaColors.primaryBlue,
                size: 24,
              ),
              const SizedBox(width: 10),
               Expanded(
                child: Text(
                  'Progress Notes',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: NilaColors.textPrimary,
                  ),
                ),
              ),
              IconButton(
                onPressed: _addProgressNote,
                tooltip: 'Add progress note',
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: 8),
           Text(
            'Record the progress you make along the way.',
            style: NilaTextStyles.caption,
          ),
          const SizedBox(height: 16),
          if (_isLoadingProgressNotes)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_progressNotes.isEmpty)
            _buildProgressNotesEmptyState()
          else
            ..._progressNotes.map(_buildProgressNoteTile),
        ],
      ),
    );
  }

  Widget _buildProgressNotesEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 20,
      ),
      decoration: BoxDecoration(
        color: NilaColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
           Icon(
            Icons.auto_stories_outlined,
            size: 32,
            color: NilaColors.textMuted,
          ),
          const SizedBox(height: 10),
           Text(
            'No progress notes yet',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: NilaColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
           Text(
            'Add a note whenever you make meaningful progress.',
            textAlign: TextAlign.center,
            style: NilaTextStyles.caption,
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _addProgressNote,
            icon: const Icon(Icons.add),
            label: const Text('Add Note'),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressNoteTile(
    DreamProgressNote note,
  ) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: NilaColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
           Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(
              Icons.circle,
              size: 8,
              color: NilaColors.primaryBlue,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  note.text,
                  style: NilaTextStyles.body.copyWith(
                    color: NilaColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _formatMilestoneDate(note.createdAt),
                  style: NilaTextStyles.caption,
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'edit') {
                _editProgressNote(note);
              } else if (value == 'delete') {
                _deleteProgressNote(note);
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'edit',
                child: Text('Edit'),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Text('Delete'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}