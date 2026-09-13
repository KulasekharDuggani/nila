import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class MemoryFolder {
  final String name;
  final String icon;
  final int color;

  const MemoryFolder({
    required this.name,
    required this.icon,
    required this.color,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'icon': icon,
      'color': color,
    };
  }

  factory MemoryFolder.fromJson(
    Map<String, dynamic> json,
  ) {
    return MemoryFolder(
      name: json['name'] as String,
      icon: json['icon'] as String? ?? 'folder',
      color: json['color'] as int? ?? 0xFF808080,
    );
  }
}

class MemoryFolderStorageService {
  static const String _storageKey =
      'nila_memory_folders';

  Future<List<MemoryFolder>> loadFolders() async {
    final preferences =
        await SharedPreferences.getInstance();

    final stored =
        preferences.getStringList(_storageKey);

    if (stored == null || stored.isEmpty) {
      final defaults = _defaultFolders();

      await saveFolders(defaults);

      return defaults;
    }

    final folders = <MemoryFolder>[];

    for (final item in stored) {
      try {
        final data =
            jsonDecode(item) as Map<String, dynamic>;

        folders.add(
          MemoryFolder.fromJson(data),
        );
      } catch (_) {
        // Ignore malformed folder records.
      }
    }

    if (folders.isEmpty) {
      final defaults = _defaultFolders();

      await saveFolders(defaults);

      return defaults;
    }

    return folders;
  }

  Future<void> saveFolders(
    List<MemoryFolder> folders,
  ) async {
    final preferences =
        await SharedPreferences.getInstance();

    final stored = folders
        .map(
          (folder) => jsonEncode(
            folder.toJson(),
          ),
        )
        .toList();

    await preferences.setStringList(
      _storageKey,
      stored,
    );
  }

  List<MemoryFolder> _defaultFolders() {
    return const [
      MemoryFolder(
        name: 'Personal',
        icon: 'personal',
        color: 0xFF2196F3,
      ),
      MemoryFolder(
        name: 'Family',
        icon: 'family',
        color: 0xFFE91E63,
      ),
      MemoryFolder(
        name: 'Education',
        icon: 'education',
        color: 0xFF673AB7,
      ),
      MemoryFolder(
        name: 'Work',
        icon: 'work',
        color: 0xFFFF9800,
      ),
      MemoryFolder(
        name: 'Other',
        icon: 'other',
        color: 0xFF808080,
      ),
    ];
  }
}