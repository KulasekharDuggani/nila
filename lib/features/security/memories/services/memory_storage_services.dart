import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/memory.dart';

class MemoryStorageService {
  static const String _storageKey = 'nila_memories';

  Future<List<Memory>> loadMemories() async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getStringList(_storageKey);

    if (stored == null || stored.isEmpty) return [];

    final memories = <Memory>[];
    var needsMigration = false;

    for (final item in stored) {
      try {
        final data = jsonDecode(item) as Map<String, dynamic>;
        final createdAt = DateTime.parse(data['createdAt'] as String);
        final oldText = data['text'] as String?;
        final title = (data['title'] as String?)?.trim();
        final description = (data['description'] as String?)?.trim();
        final category = (data['category'] as String?)?.trim();

        String finalTitle;
        String finalDescription;

        if (title != null && title.isNotEmpty) {
          finalTitle = title;
          finalDescription = description ?? '';
        } else {
          finalDescription = oldText?.trim() ?? '';
          finalTitle = _titleFromDescription(finalDescription);
          needsMigration = true;
        }

        final modifiedAt = data['modifiedAt'] != null
            ? DateTime.parse(data['modifiedAt'] as String)
            : createdAt;

        if (category == null || category.isEmpty) {
          needsMigration = true;
        }
        if (data['modifiedAt'] == null || data['description'] == null) {
          needsMigration = true;
        }

        memories.add(
          Memory(
            id: data['id'] as String,
            title: finalTitle,
            description: finalDescription,
            category: category != null && category.isNotEmpty
                ? category
                : 'Other',
            createdAt: createdAt,
            modifiedAt: modifiedAt,
          ),
        );
      } catch (_) {
        // Ignore malformed individual records.
      }
    }

    if (needsMigration) {
      await saveMemories(memories);
    }

    return memories;
  }

  String _titleFromDescription(String text) {
    if (text.isEmpty) return 'Memory';

    final firstLine = text.split('\n').first.trim();
    if (firstLine.length <= 40) return firstLine;

    return '${firstLine.substring(0, 40).trimRight()}…';
  }

  Future<void> saveMemories(List<Memory> memories) async {
    final preferences = await SharedPreferences.getInstance();

    final stored = memories.map((memory) {
      return jsonEncode({
        'id': memory.id,
        'title': memory.title,
        'description': memory.description,
        'category': memory.category,
        'createdAt': memory.createdAt.toIso8601String(),
        'modifiedAt': memory.modifiedAt.toIso8601String(),
      });
    }).toList();

    await preferences.setStringList(_storageKey, stored);
  }
}
