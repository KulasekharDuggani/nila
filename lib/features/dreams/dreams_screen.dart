import 'package:flutter/material.dart';

import '../../app/theme/nila_colors.dart';
import '../../app/theme/nila_spacing.dart';
import '../../app/theme/nila_text_style.dart';
import 'models/dream.dart';
import 'services/dreams_service.dart';

class DreamsScreen extends StatefulWidget {
  const DreamsScreen({super.key});

  @override
  State<DreamsScreen> createState() => _DreamsScreenState();
}

class _DreamsScreenState extends State<DreamsScreen> {
  final DreamService _dreamService = DreamService();

  List<Dream> _dreams = [];
  bool _isLoading = true;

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
      targetMonth: DateTime.now().month,
      targetYear: DateTime.now().year,
      targetDate: null,
    );

    await _loadDreams();
  }

  Future<void> _editDream(Dream dream) async {
    final result = await showDialog<_DreamFormResult>(
      context: context,
      builder: (_) => _DreamFormDialog(
        initialTitle: dream.title,
        initialDescription: dream.description,
        isEditing: true,
      ),
    );

    if (result == null) return;

    await _dreamService.updateDream(
      id: dream.id,
      title: result.title,
      description: result.description,
      targetMonth: dream.targetMonth,
      targetYear: dream.targetYear,
      targetDate: dream.targetDate,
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

  void _openDream(Dream dream) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _DreamDetailsScreen(dream: dream),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NilaColors.background,
      appBar: AppBar(
        title: const Text('Dreams'),
        backgroundColor: NilaColors.background,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _addDream,
            tooltip: 'Add dream',
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh: _loadDreams,
              child: _buildBody(),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addDream,
        tooltip: 'Add dream',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody() {
    if (_dreams.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(10, 20, 10, 100),
        children: [
          _buildEmptyState(),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 100),
      children: [
        _buildIntro(),
        const SizedBox(height: NilaSpacing.lg),
        ..._dreams.map(_buildDreamTile),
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
      child: const Row(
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

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 50, 24, 50),
      decoration: BoxDecoration(
        color: NilaColors.surface,
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.nightlight_round,
            size: 60,
          ),
          SizedBox(height: 18),
          Text(
            'No dreams yet',
            style: NilaTextStyles.sectionTitle,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8),
          Text(
            'When you remember a dream, save it here.',
            style: NilaTextStyles.caption,
            textAlign: TextAlign.center,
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

  const _DreamFormResult({
    required this.title,
    required this.description,
  });
}

class _DreamFormDialog extends StatefulWidget {
  final String? initialTitle;
  final String? initialDescription;
  final bool isEditing;

  const _DreamFormDialog({
    this.initialTitle,
    this.initialDescription,
    this.isEditing = false,
  });

  @override
  State<_DreamFormDialog> createState() => _DreamFormDialogState();
}

class _DreamFormDialogState extends State<_DreamFormDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController(
      text: widget.initialTitle ?? '',
    );

    _descriptionController = TextEditingController(
      text: widget.initialDescription ?? '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.isEditing ? 'Edit dream' : 'Add dream',
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
}

class _DreamDetailsScreen extends StatelessWidget {
  final Dream dream;

  const _DreamDetailsScreen({
    required this.dream,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NilaColors.background,
      appBar: AppBar(
        title: const Text('Dream'),
        backgroundColor: NilaColors.background,
        elevation: 0,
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
          if (dream.modifiedAt != dream.createdAt) ...[
            const SizedBox(height: 3),
            Text(
              'Modified ${_formatDate(dream.modifiedAt)}',
              style: NilaTextStyles.caption.copyWith(fontSize: 13),
            ),
          ],
          const SizedBox(height: 24),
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