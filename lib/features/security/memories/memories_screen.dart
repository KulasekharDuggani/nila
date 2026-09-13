import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/theme/nila_colors.dart';
import '../../../app/theme/nila_spacing.dart';
import '../../../app/theme/nila_text_style.dart';
import 'memory_details_screen.dart';
import 'models/memory.dart';
import 'services/memory_service.dart';
import 'services/memory_folder_storage_service.dart';

enum MemorySort {
  newest,
  oldest,
  alphabeticalAscending,
  alphabeticalDescending,
}

class MemoriesScreen extends StatefulWidget {
  const MemoriesScreen({super.key});

  @override
  State<MemoriesScreen> createState() => _MemoriesScreenState();
}

class _MemoriesScreenState extends State<MemoriesScreen> {
  final MemoryService _memoryService = MemoryService();

  final MemoryFolderStorageService _folderStorageService =
      MemoryFolderStorageService();

  List<Memory> _memories = [];
  List<MemoryFolder> _folders = [];

  bool _isLoading = true;

  MemorySort _sort = MemorySort.newest;

  @override
  void initState() {
    super.initState();
    _loadMemories();
    _loadFolders();
  }

  // ============================================================
  // FOLDER ICONS
  // ============================================================

  IconData _iconFromName(String icon) {
    switch (icon) {
      case 'personal':
        return Icons.person_outline;

      case 'family':
        return Icons.family_restroom;

      case 'education':
        return Icons.school_outlined;

      case 'work':
        return Icons.work_outline;

      case 'travel':
        return Icons.flight_takeoff;

      case 'friends':
        return Icons.people_outline;

      case 'home':
        return Icons.home_outlined;

      case 'favorite':
        return Icons.favorite_outline;

      case 'star':
        return Icons.star_outline;

      case 'folder':
      default:
        return Icons.folder_outlined;
    }
  }

  // ============================================================
  // LOAD FOLDERS
  // ============================================================

  Future<void> _loadFolders() async {
    final folders = await _folderStorageService.loadFolders();

    if (!mounted) return;

    setState(() {
      _folders = folders;
    });
  }

  // ============================================================
  // LOAD MEMORIES
  // ============================================================

  Future<void> _loadMemories() async {
    final memories = await _memoryService.loadMemories();

    if (!mounted) return;

    setState(() {
      _memories = memories;
      _sortMemories();
      _isLoading = false;
    });
  }

  // ============================================================
  // SMART FOLDER COLORS
  // ============================================================

  int _colorForNewFolder(String name) {
    final lowerName = name.toLowerCase();

    // Category-aware palettes. Each category has multiple
    // related shades so new folders do not all look identical.
    const personalPalette = <int>[
      0xFF2196F3,
      0xFF1976D2,
      0xFF42A5F5,
      0xFF00ACC1,
    ];

    const familyPalette = <int>[
      0xFFE91E63,
      0xFFD81B60,
      0xFFEC407A,
      0xFFAD1457,
    ];

    const educationPalette = <int>[
      0xFF673AB7,
      0xFF512DA8,
      0xFF7E57C2,
      0xFF3949AB,
    ];

    const workPalette = <int>[
      0xFFFF9800,
      0xFFF57C00,
      0xFFFFB300,
      0xFFEF6C00,
    ];

    const travelPalette = <int>[
      0xFF009688,
      0xFF00897B,
      0xFF26A69A,
      0xFF00ACC1,
    ];

    const friendsPalette = <int>[
      0xFF4CAF50,
      0xFF388E3C,
      0xFF66BB6A,
      0xFF2E7D32,
    ];

    const homePalette = <int>[
      0xFF607D8B,
      0xFF795548,
      0xFFA1887F,
      0xFF546E7A,
    ];

    const importantPalette = <int>[
      0xFFF44336,
      0xFFD32F2F,
      0xFFEF5350,
      0xFFC62828,
    ];

    const fallbackPalette = <int>[
      0xFF5C6BC0,
      0xFF8E24AA,
      0xFF43A047,
      0xFFFB8C00,
      0xFF00897B,
      0xFF6D4C41,
      0xFF3949AB,
      0xFF7CB342,
    ];

    List<int> selectedPalette = fallbackPalette;

    if (_containsAny(lowerName, [
      'personal',
      'myself',
      'profile',
      'self',
    ])) {
      selectedPalette = personalPalette;
    } else if (_containsAny(lowerName, [
      'family',
      'parent',
      'parents',
      'mother',
      'father',
      'sister',
      'brother',
      'relative',
      'relatives',
    ])) {
      selectedPalette = familyPalette;
    } else if (_containsAny(lowerName, [
      'education',
      'study',
      'studies',
      'college',
      'school',
      'university',
      'exam',
      'learning',
      'course',
    ])) {
      selectedPalette = educationPalette;
    } else if (_containsAny(lowerName, [
      'work',
      'job',
      'career',
      'office',
      'project',
      'business',
      'professional',
    ])) {
      selectedPalette = workPalette;
    } else if (_containsAny(lowerName, [
      'travel',
      'trip',
      'trips',
      'vacation',
      'holiday',
      'tour',
      'journey',
      'places',
    ])) {
      selectedPalette = travelPalette;
    } else if (_containsAny(lowerName, [
      'friend',
      'friends',
      'social',
      'people',
      'group',
    ])) {
      selectedPalette = friendsPalette;
    } else if (_containsAny(lowerName, [
      'home',
      'house',
      'room',
      'living',
    ])) {
      selectedPalette = homePalette;
    } else if (_containsAny(lowerName, [
      'important',
      'urgent',
      'priority',
      'critical',
    ])) {
      selectedPalette = importantPalette;
    }

    final usedColors = _folders
        .map((folder) => folder.color)
        .toSet();

    // First use an unused shade from the matching category.
    for (final color in selectedPalette) {
      if (!usedColors.contains(color)) {
        return color;
      }
    }

    // If that category has exhausted its shades, use an
    // unused color from the general palette.
    for (final color in fallbackPalette) {
      if (!usedColors.contains(color)) {
        return color;
      }
    }

    // If all colors are already in use, cycle through the
    // category shades instead of falling back to one color.
    return selectedPalette[
      _folders.length % selectedPalette.length
    ];
  }

  bool _containsAny(
    String text,
    List<String> words,
  ) {
    return words.any(
      (word) => text.contains(word),
    );
  }

  // ============================================================
  // CREATE FOLDER
  // ============================================================

  Future<void> _createFolder() async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => const _CreateFolderDialog(),
    );

    if (!mounted ||
        result == null ||
        result.trim().isEmpty) {
      return;
    }

    final name = result.trim();

    final alreadyExists = _folders.any(
      (folder) =>
          folder.name.toLowerCase() ==
          name.toLowerCase(),
    );

    if (alreadyExists) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'A folder with this name already exists.',
          ),
        ),
      );

      return;
    }

    final folder = MemoryFolder(
      name: name,
      icon: 'folder',
      color: _colorForNewFolder(name),
    );

    final updatedFolders = [
      ..._folders,
      folder,
    ];

    await _folderStorageService.saveFolders(
      updatedFolders,
    );

    if (!mounted) return;

    setState(() {
      _folders = updatedFolders;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '"$name" folder created',
        ),
      ),
    );
  }

  // ============================================================
  // ADD MEMORY
  // ============================================================

  Future<void> _addMemory() async {
    if (_folders.isEmpty) {
      await _loadFolders();
    }

    if (!mounted || _folders.isEmpty) {
      return;
    }

    final result = await showDialog<_MemoryFormResult>(
      context: context,
      builder: (_) => _MemoryFormDialog(
        title: 'Add memory',
        folders: _folders,
      ),
    );

    if (result == null) return;

    final memory = await _memoryService.addMemory(
      title: result.title,
      description: result.description,
      category: result.category,
    );

    if (!mounted) return;

    setState(() {
      _memories.insert(0, memory);
      _sortMemories();
    });
  }


  // ============================================================
  // EDIT MEMORY
  // ============================================================

  Future<void> _editMemory(Memory memory) async {
    final result = await showDialog<_MemoryFormResult>(
      context: context,
      builder: (_) => _MemoryFormDialog(
        title: 'Edit memory',
        folders: _folders,
        initialTitle: memory.title,
        initialDescription: memory.description,
        initialCategory: memory.category,
      ),
    );

    if (result == null) return;

    final updatedMemory = await _memoryService.updateMemory(
      id: memory.id,
      title: result.title,
      description: result.description,
      category: result.category,
    );

    if (!mounted) return;

    setState(() {
      final index = _memories.indexWhere(
        (item) => item.id == memory.id,
      );

      if (index != -1) {
        _memories[index] = updatedMemory;
        _sortMemories();
      }
    });
  }

  Future<void> _showMemoryActions(Memory memory) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: NilaColors.surface,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Edit memory'),
              onTap: () => Navigator.of(context).pop('edit'),
            ),
            ListTile(
              leading: const Icon(Icons.close),
              title: const Text('Cancel'),
              onTap: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );

    if (action == 'edit' && mounted) {
      await _editMemory(memory);
    }
  }

  // ============================================================
  // EDIT FOLDER
  // ============================================================

  Future<void> _editFolder(MemoryFolder folder) async {
    final newName = await showDialog<String>(
      context: context,
      builder: (_) => _CreateFolderDialog(
        title: 'Edit folder',
        initialName: folder.name,
        actionLabel: 'Save',
      ),
    );

    if (!mounted ||
        newName == null ||
        newName.trim().isEmpty) {
      return;
    }

    final trimmedName = newName.trim();

    final duplicate = _folders.any(
      (item) =>
          item.name.toLowerCase() == trimmedName.toLowerCase() &&
          item.name.toLowerCase() != folder.name.toLowerCase(),
    );

    if (duplicate) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'A folder with this name already exists.',
          ),
        ),
      );
      return;
    }

    if (trimmedName == folder.name) {
      return;
    }

    final updatedFolder = MemoryFolder(
      name: trimmedName,
      icon: folder.icon,
      color: folder.color,
    );

    final updatedFolders = _folders.map((item) {
      return item.name == folder.name ? updatedFolder : item;
    }).toList();

    final memoriesToUpdate = _memories
        .where((memory) => memory.category == folder.name)
        .toList();

    final updatedMemories = <Memory>[];

    for (final memory in memoriesToUpdate) {
      final updatedMemory = await _memoryService.updateMemory(
        id: memory.id,
        title: memory.title,
        description: memory.description,
        category: trimmedName,
      );

      updatedMemories.add(updatedMemory);
    }

    await _folderStorageService.saveFolders(updatedFolders);

    if (!mounted) return;

    setState(() {
      _folders = updatedFolders;

      for (final updatedMemory in updatedMemories) {
        final index = _memories.indexWhere(
          (item) => item.id == updatedMemory.id,
        );

        if (index != -1) {
          _memories[index] = updatedMemory;
        }
      }

      _sortMemories();
    });
  }

  Future<void> _showFolderActions(MemoryFolder folder) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: NilaColors.surface,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Edit folder'),
              onTap: () => Navigator.of(context).pop('edit'),
            ),
            ListTile(
              leading: const Icon(Icons.close),
              title: const Text('Cancel'),
              onTap: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );

    if (action == 'edit' && mounted) {
      await _editFolder(folder);
    }
  }

  // ============================================================
  // DELETE MEMORY
  // ============================================================

  Future<bool> _requestDelete(Memory memory) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        bool deleteConfirmed = false;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Delete memory?'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Are you sure you want to delete "${memory.title}"?',
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Yes, delete it'),
                    subtitle: const Text(
                      'I understand this memory will be removed.',
                    ),
                    value: deleteConfirmed,
                    onChanged: (value) {
                      setDialogState(() {
                        deleteConfirmed = value;
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: deleteConfirmed
                      ? () => Navigator.of(context).pop(true)
                      : null,
                  child: const Text('Continue'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != true) {
      return false;
    }

    await _memoryService.deleteMemory(memory.id);

    if (!mounted) return true;

    setState(() {
      _memories.removeWhere(
        (item) => item.id == memory.id,
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Memory deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            await _memoryService.restoreMemory(memory);

            if (!mounted) return;

            setState(() {
              _memories.add(memory);
              _sortMemories();
            });
          },
        ),
      ),
    );

    return true;
  }

  // ============================================================
  // SORT MEMORIES
  // ============================================================

  void _sortMemories() {
    switch (_sort) {
      case MemorySort.newest:
        _memories.sort(
          (a, b) => b.createdAt.compareTo(a.createdAt),
        );
        break;

      case MemorySort.oldest:
        _memories.sort(
          (a, b) => a.createdAt.compareTo(b.createdAt),
        );
        break;

      case MemorySort.alphabeticalAscending:
        _memories.sort(
          (a, b) => a.title
              .toLowerCase()
              .compareTo(b.title.toLowerCase()),
        );
        break;

      case MemorySort.alphabeticalDescending:
        _memories.sort(
          (a, b) => b.title
              .toLowerCase()
              .compareTo(a.title.toLowerCase()),
        );
        break;
    }
  }

  // ============================================================
  // SORT OPTIONS
  // ============================================================

  Future<void> _showSortOptions() async {
    final selected = await showModalBottomSheet<MemorySort>(
      context: context,
      backgroundColor: NilaColors.surface,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(NilaSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Sort memories',
                style: NilaTextStyles.sectionTitle,
              ),
              const SizedBox(height: NilaSpacing.md),

              _SortOption(
                'Date',
                'Newest first',
                _sort == MemorySort.newest,
                () => Navigator.pop(
                  context,
                  MemorySort.newest,
                ),
              ),

              _SortOption(
                'Date',
                'Oldest first',
                _sort == MemorySort.oldest,
                () => Navigator.pop(
                  context,
                  MemorySort.oldest,
                ),
              ),

              _SortOption(
                'Letters',
                'A → Z',
                _sort == MemorySort.alphabeticalAscending,
                () => Navigator.pop(
                  context,
                  MemorySort.alphabeticalAscending,
                ),
              ),

              _SortOption(
                'Letters',
                'Z → A',
                _sort == MemorySort.alphabeticalDescending,
                () => Navigator.pop(
                  context,
                  MemorySort.alphabeticalDescending,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (selected == null || !mounted) return;

    setState(() {
      _sort = selected;
      _sortMemories();
    });
  }

  // ============================================================
  // SHARE FOLDER
  // ============================================================

  Future<void> _shareCategory(String category) async {
    final memories = _memories
        .where(
          (memory) => memory.category == category,
        )
        .toList();

    if (memories.isEmpty) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This folder is empty'),
        ),
      );

      return;
    }

    final buffer = StringBuffer(
      '$category memories\n\n',
    );

    for (final memory in memories) {
      buffer.writeln(memory.title);
      buffer.writeln(memory.description);
      buffer.writeln(
        'Created on: ${_formatDate(memory.createdAt)}',
      );
      buffer.writeln();
    }

    await SharePlus.instance.share(
      ShareParams(
        text: buffer.toString(),
        subject: '$category memories',
      ),
    );
  }

  // ============================================================
  // DATE FORMAT
  // ============================================================

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    final hour = date.hour % 12 == 0
        ? 12
        : date.hour % 12;

    final minute = date.minute.toString().padLeft(2, '0');

    final period = date.hour >= 12
        ? 'PM'
        : 'AM';

    return '$day/$month/${date.year} • $hour:$minute $period';
  }

  // ============================================================
  // MAIN BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NilaColors.background,

      appBar: AppBar(
        backgroundColor: NilaColors.background,
        title: const Text(
          'Memories',
          style: TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _showSortOptions,
            icon: const Icon(
              Icons.filter_list_outlined,
              color: NilaColors.primaryBlue,
            ),
            tooltip: 'Sort memories',
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: _addMemory,
        backgroundColor: NilaColors.primaryBlue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),

      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: NilaColors.primaryBlue,
              ),
            )
          : _buildBody(),
    );
  }

  // ============================================================
  // BODY
  // ============================================================

  Widget _buildBody() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        10,
        NilaSpacing.md,
        10,
        100,
      ),
      physics: const BouncingScrollPhysics(),
      children: [
        _buildFolders(),

        const SizedBox(
          height: NilaSpacing.lg,
        ),

        const Text(
          'All memories',
          style: NilaTextStyles.sectionTitle,
        ),

        const SizedBox(
          height: NilaSpacing.md,
        ),

        if (_memories.isEmpty)
          _buildNoMemoriesState()
        else
          ..._memories.map(_buildMemoryTile),
      ],
    );
  }

  // ============================================================
  // FOLDERS
  // ============================================================

  Widget _buildFolders() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Folders',
                style: NilaTextStyles.sectionTitle,
              ),
            ),

            IconButton(
              onPressed: _createFolder,
              visualDensity: VisualDensity.compact,
              icon: const Icon(
                Icons.add_circle_outline,
                color: NilaColors.primaryBlue,
                size: 27,
              ),
              tooltip: 'Create folder',
            ),
          ],
        ),

        const SizedBox(
          height: NilaSpacing.sm,
        ),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _folders.length,
          gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,

            crossAxisSpacing: 8,
            mainAxisSpacing: 8,

            mainAxisExtent: 96,
          ),
          itemBuilder: (_, index) {
            final folder = _folders[index];

            final count = _memories
                .where(
                  (memory) =>
                      memory.category == folder.name,
                )
                .length;

            final style = _MemoryCategoryStyle(
              icon: _iconFromName(folder.icon),
              color: Color(folder.color),
            );

            return InkWell(
              borderRadius: BorderRadius.circular(18),

              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        _MemoryCategoryScreen(
                      category: folder.name,
                      memories: _memories
                          .where(
                            (memory) =>
                                memory.category ==
                                folder.name,
                          )
                          .toList(),
                      onShare: () =>
                          _shareCategory(folder.name),
                      onEdit: _editMemory,
                      formatDate: _formatDate,
                    ),
                  ),
                );
              },

              onLongPress: () => _showFolderActions(folder),

              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: 6,
                ),

                decoration: BoxDecoration(
                  color: NilaColors.surface,
                  borderRadius:
                      BorderRadius.circular(18),
                ),

                child: Row(
                  children: [
                    // --------------------------------
                    // FOLDER ICON
                    // --------------------------------

                    Container(
                      width: 58,
                      height: 58,

                      decoration: BoxDecoration(
                        color: style.color.withValues(
                          alpha: 0.13,
                        ),
                        borderRadius:
                            BorderRadius.circular(15),
                      ),

                      child: Icon(
                        style.icon,
                        color: style.color,
                        size: 32,
                      ),
                    ),

                    const SizedBox(
                      width: 10,
                    ),

                    // --------------------------------
                    // FOLDER NAME + COUNT
                    // --------------------------------

                    Expanded(
                      child: Column(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            folder.name,
                            style: const TextStyle(
                              color: NilaColors.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),

                          const SizedBox(
                            height: 3,
                          ),

                          Text(
                            '$count ${count == 1 ? 'memory' : 'memories'}',

                            style:
                                NilaTextStyles.caption
                                    .copyWith(
                              fontSize: 13,
                            ),

                            maxLines: 1,
                            overflow:
                                TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  // ============================================================
  // MEMORY TILE
  // ============================================================

  Widget _buildMemoryTile(Memory memory) {
    // Find the folder that owns this memory.
    final matchingFolders = _folders
        .where(
          (folder) => folder.name == memory.category,
        )
        .toList();

    final folder = matchingFolders.isNotEmpty
        ? matchingFolders.first
        : null;

    // Use the exact same color stored for the folder.
    final categoryColor = folder != null
        ? Color(folder.color)
        : NilaColors.textSecondary;

    return Padding(
      padding: const EdgeInsets.only(
        bottom: NilaSpacing.sm,
      ),
      child: Dismissible(
        key: ValueKey(memory.id),
        direction: DismissDirection.endToStart,

        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(
            right: NilaSpacing.lg,
          ),
          decoration: BoxDecoration(
            color: Colors.red.withValues(
              alpha: 0.15,
            ),
            borderRadius: BorderRadius.circular(
              NilaSpacing.cardRadius,
            ),
          ),
          child: const Icon(
            Icons.delete_outline,
            color: Colors.redAccent,
          ),
        ),

        confirmDismiss: (_) =>
            _requestDelete(memory),

        child: InkWell(
          borderRadius: BorderRadius.circular(
            NilaSpacing.cardRadius,
          ),

          onTap: () async {
            await Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) =>
                    MemoryDetailsScreen(
                  memory: memory,
                ),
              ),
            );

            _loadMemories();
            _loadFolders();
          },

          onLongPress: () => _showMemoryActions(memory),

          child: Container(
            padding: const EdgeInsets.all(
              NilaSpacing.md,
            ),
            decoration: BoxDecoration(
              color: NilaColors.surface,
              borderRadius: BorderRadius.circular(
                NilaSpacing.cardRadius,
              ),
            ),

            child: Row(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.psychology_outlined,
                  color: NilaColors.primaryBlue,
                  size: 30,
                ),

                const SizedBox(
                  width: NilaSpacing.md,
                ),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              memory.title,
                              style:
                                  NilaTextStyles.body,
                              maxLines: 1,
                              overflow:
                                  TextOverflow.ellipsis,
                            ),
                          ),

                          const SizedBox(width: 6),

                          Flexible(
                            child: Container(
                              padding:
                                  const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: categoryColor
                                    .withValues(
                                  alpha: 0.10,
                                ),
                                borderRadius:
                                    BorderRadius.circular(
                                  20,
                                ),
                              ),
                              child: Text(
                                memory.category,
                                style:
                                    NilaTextStyles.caption
                                        .copyWith(
                                  color: categoryColor,
                                  fontSize: 13,
                                  fontWeight:
                                      FontWeight.w700,
                                ),
                                maxLines: 1,
                                overflow:
                                    TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(
                        height: NilaSpacing.xs,
                      ),

                      Text(
                        memory.description,
                        style:
                            NilaTextStyles.caption,
                        maxLines: 2,
                        overflow:
                            TextOverflow.ellipsis,
                      ),

                      const SizedBox(
                        height: NilaSpacing.sm,
                      ),

                      Text(
                        'Created: ${_formatDate(memory.createdAt)}',
                        style:
                            NilaTextStyles.caption,
                      ),

                      Text(
                        'Modified: ${_formatDate(memory.modifiedAt)}',
                        style:
                            NilaTextStyles.caption,
                      ),
                    ],
                  ),
                ),

                IconButton(
                  onPressed: () =>
                      _requestDelete(memory),
                  visualDensity:
                      VisualDensity.compact,
                  icon: const Icon(
                    Icons.delete_outline,
                    color:
                        NilaColors.textSecondary,
                  ),
                  tooltip: 'Delete memory',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // NO MEMORIES STATE
  // ============================================================

  Widget _buildNoMemoriesState() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: NilaSpacing.lg,
      ),
      child: Column(
        children: [
          const Icon(
            Icons.psychology_outlined,
            size: 48,
            color: NilaColors.primaryBlue,
          ),

          const SizedBox(
            height: NilaSpacing.md,
          ),

          const Text(
            'No memories yet',
            style: NilaTextStyles.sectionTitle,
          ),

          const SizedBox(
            height: NilaSpacing.sm,
          ),

          const Text(
            'Create a memory and organize it into a folder.',
            style: NilaTextStyles.caption,
            textAlign: TextAlign.center,
          ),

          const SizedBox(
            height: NilaSpacing.lg,
          ),

          FilledButton.icon(
            onPressed: _addMemory,
            icon: const Icon(Icons.add),
            label: const Text('Add memory'),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// MEMORY CATEGORY SCREEN
// ============================================================

class _MemoryCategoryScreen extends StatelessWidget {
  final String category;
  final List<Memory> memories;
  final VoidCallback onShare;
  final Future<void> Function(Memory) onEdit;
  final String Function(DateTime) formatDate;

  const _MemoryCategoryScreen({
    required this.category,
    required this.memories,
    required this.onShare,
    required this.onEdit,
    required this.formatDate,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NilaColors.background,

      appBar: AppBar(
        title: Text(category),
        actions: [
          IconButton(
            onPressed:
                memories.isEmpty ? null : onShare,
            icon: const Icon(
              Icons.share_outlined,
            ),
            tooltip: 'Share folder',
          ),
        ],
      ),

      body: memories.isEmpty
          ? const Center(
              child: Text(
                'This folder is empty',
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(
                NilaSpacing.lg,
              ),
              itemCount: memories.length,

              separatorBuilder: (_, _) =>
                  const SizedBox(
                height: NilaSpacing.sm,
              ),

              itemBuilder: (_, index) {
                final memory = memories[index];

                return InkWell(
                  onTap: () =>
                      Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          MemoryDetailsScreen(
                        memory: memory,
                      ),
                    ),
                  ),

                  onLongPress: () => onEdit(memory),

                  borderRadius:
                      BorderRadius.circular(
                    NilaSpacing.cardRadius,
                  ),

                  child: Container(
                    padding: const EdgeInsets.all(
                      NilaSpacing.md,
                    ),
                    decoration: BoxDecoration(
                      color: NilaColors.surface,
                      borderRadius:
                          BorderRadius.circular(
                        NilaSpacing.cardRadius,
                      ),
                    ),

                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          memory.title,
                          style:
                              NilaTextStyles.body,
                        ),

                        const SizedBox(
                          height: NilaSpacing.xs,
                        ),

                        Text(
                          memory.description,
                          style:
                              NilaTextStyles.caption,
                          maxLines: 3,
                          overflow:
                              TextOverflow.ellipsis,
                        ),

                        const SizedBox(
                          height: NilaSpacing.sm,
                        ),

                        Text(
                          'Created: ${formatDate(memory.createdAt)}',
                          style:
                              NilaTextStyles.caption,
                        ),

                        Text(
                          'Modified: ${formatDate(memory.modifiedAt)}',
                          style:
                              NilaTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// ============================================================
// SORT OPTION
// ============================================================

class _SortOption extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _SortOption(
    this.title,
    this.subtitle,
    this.selected,
    this.onTap,
  );

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,

      leading: Icon(
        selected
            ? Icons.radio_button_checked
            : Icons.radio_button_off,
        color: selected
            ? NilaColors.primaryBlue
            : NilaColors.textSecondary,
      ),

      title: Text(title),
      subtitle: Text(subtitle),
    );
  }
}

// ============================================================
// MEMORY FORM RESULT
// ============================================================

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

// ============================================================
// ADD MEMORY DIALOG
// ============================================================

class _MemoryFormDialog extends StatefulWidget {
  final String title;
  final List<MemoryFolder> folders;
  final String initialTitle;
  final String initialDescription;
  final String initialCategory;

  const _MemoryFormDialog({
    required this.title,
    required this.folders,
    this.initialTitle = '',
    this.initialDescription = '',
    this.initialCategory = '',
  });

  @override
  State<_MemoryFormDialog> createState() =>
      _MemoryFormDialogState();
}

class _MemoryFormDialogState
    extends State<_MemoryFormDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late String _category;

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController(
      text: widget.initialTitle,
    );

    _descriptionController = TextEditingController(
      text: widget.initialDescription,
    );

    _category = widget.initialCategory.isNotEmpty
        ? widget.initialCategory
        : widget.folders.first.name;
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

    if (title.isEmpty || description.isEmpty) {
      return;
    }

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
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'Memory title',
              ),
            ),
            const SizedBox(height: NilaSpacing.md),
            TextField(
              controller: _descriptionController,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'What should NILA remember?',
              ),
            ),
            const SizedBox(height: NilaSpacing.md),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Folder',
              ),
              items: widget.folders
                  .map(
                    (folder) => DropdownMenuItem<String>(
                      value: folder.name,
                      child: Text(
                        folder.name,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value == null) return;

                setState(() {
                  _category = value;
                });
              },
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
          child: Text(
            widget.initialTitle.isEmpty ? 'Save' : 'Update',
          ),
        ),
      ],
    );
  }
}

// ============================================================
// CREATE FOLDER DIALOG
// ============================================================

class _CreateFolderDialog extends StatefulWidget {
  final String title;
  final String initialName;
  final String actionLabel;

  const _CreateFolderDialog({
    this.title = 'Create folder',
    this.initialName = '',
    this.actionLabel = 'Create',
  });

  @override
  State<_CreateFolderDialog> createState() =>
      _CreateFolderDialogState();
}

class _CreateFolderDialogState
    extends State<_CreateFolderDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();

    _controller = TextEditingController(
      text: widget.initialName,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _saveFolder() {
    final name = _controller.text.trim();

    if (name.isEmpty) {
      return;
    }

    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: NilaColors.surface,
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          labelText: 'Folder name',
          hintText: 'e.g. Travel',
        ),
        onSubmitted: (_) => _saveFolder(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saveFolder,
          child: Text(widget.actionLabel),
        ),
      ],
    );
  }
}

// ============================================================
// FOLDER VISUAL STYLE
// ============================================================

class _MemoryCategoryStyle {
  final IconData icon;
  final Color color;

  const _MemoryCategoryStyle({
    required this.icon,
    required this.color,
  });
}