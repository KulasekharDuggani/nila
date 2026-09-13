import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/theme/nila_colors.dart';
import '../../../app/theme/nila_spacing.dart';
import '../../../app/theme/nila_text_style.dart';
import 'models/memory.dart';
import 'services/memory_service.dart';

class MemoryDetailsScreen extends StatefulWidget {
  final Memory memory;

  const MemoryDetailsScreen({
    super.key,
    required this.memory,
  });

  @override
  State<MemoryDetailsScreen> createState() =>
      _MemoryDetailsScreenState();
}

class _MemoryDetailsScreenState
    extends State<MemoryDetailsScreen> {
  final MemoryService _memoryService = MemoryService();

  late Memory _memory;

  @override
  void initState() {
    super.initState();
    _memory = widget.memory;
  }

  Future<void> _editMemory() async {
    final result = await showDialog<_MemoryFormResult>(
      context: context,
      builder: (_) => _MemoryFormDialog(
        title: 'Edit memory',
        initialTitle: _memory.title,
        initialDescription: _memory.description,
        initialCategory: _memory.category,
      ),
    );

    if (result == null) return;

    try {
      final updated = await _memoryService.updateMemory(
        id: _memory.id,
        title: result.title,
        description: result.description,
        category: result.category,
      );

      if (!mounted) return;

      setState(() {
        _memory = updated;
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update memory: $error')),
      );
    }
  }

  Future<void> _shareMemory() async {
    final text =
        '${_memory.title}\n\n${_memory.description}\n\n'
        'Created on: ${_formatDate(_memory.createdAt)}\n'
        'Modified on: ${_formatDate(_memory.modifiedAt)}';

    await SharePlus.instance.share(
      ShareParams(text: text, subject: _memory.title),
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '$day/$month/$year • $hour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NilaColors.background,
      appBar: AppBar(
        backgroundColor: NilaColors.background,
        elevation: 0,
        title: const Text(
          'Memory',
          style: TextStyle(
            color: NilaColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _editMemory,
            icon: const Icon(
              Icons.edit_outlined,
              color: NilaColors.primaryBlue,
            ),
            tooltip: 'Edit',
          ),
          PopupMenuButton<String>(
            icon: const Icon(
              Icons.more_vert,
              color: NilaColors.textPrimary,
            ),
            onSelected: (value) {
              if (value == 'share') _shareMemory();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'share',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.share_outlined),
                  title: Text('Share'),
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(NilaSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _memory.title,
              style: const TextStyle(
                color: NilaColors.textPrimary,
                fontSize: 25,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: NilaSpacing.sm),
            Row(
              children: [
                const Icon(Icons.folder_outlined, size: 18, color: NilaColors.primaryBlue),
                const SizedBox(width: NilaSpacing.xs),
                Text(_memory.category, style: NilaTextStyles.caption),
              ],
            ),
            const SizedBox(height: NilaSpacing.lg),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(NilaSpacing.lg),
              decoration: BoxDecoration(
                color: NilaColors.surface,
                borderRadius: BorderRadius.circular(
                  NilaSpacing.cardRadius,
                ),
              ),
              child: Text(
                _memory.description.isEmpty
                    ? 'No description.'
                    : _memory.description,
                style: NilaTextStyles.body,
              ),
            ),
            const SizedBox(height: NilaSpacing.xl),
            Text(
              'Created on',
              style: NilaTextStyles.caption,
            ),
            const SizedBox(height: NilaSpacing.xs),
            Text(
              _formatDate(_memory.createdAt),
              style: NilaTextStyles.body,
            ),
            const SizedBox(height: NilaSpacing.md),
            Text(
              'Modified on',
              style: NilaTextStyles.caption,
            ),
            const SizedBox(height: NilaSpacing.xs),
            Text(
              _formatDate(_memory.modifiedAt),
              style: NilaTextStyles.body,
            ),
          ],
        ),
      ),
    );
  }
}

class _MemoryFormResult {
  final String title;
  final String description;
  final String category;

  const _MemoryFormResult({
    required this.title,
    required this.description,
    required this.category,
  });
}

class _MemoryFormDialog extends StatefulWidget {
  final String title;
  final String initialTitle;
  final String initialDescription;
  final String initialCategory;

  const _MemoryFormDialog({
    required this.title,
    required this.initialTitle,
    required this.initialDescription,
    required this.initialCategory,
  });

  @override
  State<_MemoryFormDialog> createState() => _MemoryFormDialogState();
}

class _MemoryFormDialogState extends State<_MemoryFormDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late String _category;

  @override
  void initState() {
    super.initState();
    _titleController =
        TextEditingController(text: widget.initialTitle);
    _descriptionController =
        TextEditingController(text: widget.initialDescription);
    _category = widget.initialCategory;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _save() {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();

    if (title.isEmpty || description.isEmpty) return;

    Navigator.of(context).pop(
      _MemoryFormResult(
        title: title,
        description: description,
        category: _category,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: NilaColors.surface,
      title: Text(
        widget.title,
        style: const TextStyle(
          color: NilaColors.textPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              autofocus: true,
              maxLines: 1,
              textInputAction: TextInputAction.next,
              style: const TextStyle(
                color: NilaColors.textPrimary,
              ),
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'Memory title',
              ),
            ),
            const SizedBox(height: NilaSpacing.md),
            TextField(
              controller: _descriptionController,
              maxLines: 6,
              style: const TextStyle(
                color: NilaColors.textPrimary,
              ),
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'What should NILA remember?',
              ),
            ),
            const SizedBox(height: NilaSpacing.md),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Folder'),
              items: memoryCategories
                  .map((category) => DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      ))
                  .toList(),
              onChanged: (value) => setState(() {
                _category = value ?? 'Other';
              }),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
