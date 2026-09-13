import 'package:uuid/uuid.dart';

import '../models/memory.dart';
import 'memory_storage_services.dart';

class MemoryService {
  final MemoryStorageService _storage;
  final Uuid _uuid = const Uuid();

  MemoryService({
    MemoryStorageService? storage,
  }) : _storage = storage ?? MemoryStorageService();

  Future<List<Memory>> loadMemories() => _storage.loadMemories();

  Future<Memory> addMemory({
    required String title,
    required String description,
    required String category,
  }) async {
    final memories = await _storage.loadMemories();
    final now = DateTime.now();

    final memory = Memory(
      id: _uuid.v4(),
      title: title.trim(),
      description: description.trim(),
      category: category,
      createdAt: now,
      modifiedAt: now,
    );

    memories.insert(0, memory);
    await _storage.saveMemories(memories);
    return memory;
  }

  Future<Memory> updateMemory({
    required String id,
    required String title,
    required String description,
    required String category,
  }) async {
    final memories = await _storage.loadMemories();
    final index = memories.indexWhere((memory) => memory.id == id);

    if (index == -1) {
      throw StateError('Memory not found');
    }

    final updated = memories[index].copyWith(
      title: title.trim(),
      description: description.trim(),
      category: category,
      modifiedAt: DateTime.now(),
    );

    memories[index] = updated;
    await _storage.saveMemories(memories);
    return updated;
  }


  Future<void> restoreMemory(Memory memory) async {
    final memories = await _storage.loadMemories();
    if (memories.any((item) => item.id == memory.id)) return;
    memories.add(memory);
    await _storage.saveMemories(memories);
  }

  Future<void> deleteMemory(String id) async {
    final memories = await _storage.loadMemories();
    memories.removeWhere((memory) => memory.id == id);
    await _storage.saveMemories(memories);
  }
}
