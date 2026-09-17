import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/dream.dart';

class DreamService {
  static const String _storageKey = 'nila_dreams';

  final Uuid _uuid = const Uuid();

  Future<List<Dream>> getDreams() async {
    final prefs = await SharedPreferences.getInstance();
    final rawDreams = prefs.getStringList(_storageKey) ?? [];

    final dreams = <Dream>[];

    for (final raw in rawDreams) {
      try {
        final json = jsonDecode(raw) as Map<String, dynamic>;
        dreams.add(Dream.fromJson(json));
      } catch (_) {
        // Ignore invalid stored dream entries.
      }
    }

    dreams.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return dreams;
  }

  Future<Dream> addDream({
    required String title,
    required String description,
    required String ownerUserId,
    required int targetMonth,
    required int targetYear,
    DateTime? targetDate,
    List<String> collaboratorUserIds = const [],
  }) async {
    final now = DateTime.now();

    final dream = Dream(
      id: _uuid.v4(),
      title: title,
      description: description,
      ownerUserId: ownerUserId,
      collaboratorUserIds: collaboratorUserIds,
      targetMonth: targetMonth,
      targetYear: targetYear,
      targetDate: targetDate,
      isCompleted: false,
      completedAt: null,
      createdAt: now,
      modifiedAt: now,
    );

    final dreams = await getDreams();
    dreams.insert(0, dream);

    await _saveDreams(dreams);

    return dream;
  }

  Future<Dream> updateDream({
    required String id,
    required String title,
    required String description,
    required int targetMonth,
    required int targetYear,
    DateTime? targetDate,
  }) async {
    final dreams = await getDreams();

    final index = dreams.indexWhere((dream) => dream.id == id);

    if (index == -1) {
      throw Exception('Dream not found');
    }

    final updatedDream = dreams[index].copyWith(
      title: title,
      description: description,
      targetMonth: targetMonth,
      targetYear: targetYear,
      targetDate: targetDate,
      modifiedAt: DateTime.now(),
    );

    dreams[index] = updatedDream;

    await _saveDreams(dreams);

    return updatedDream;
  }

  Future<void> deleteDream(String id) async {
    final dreams = await getDreams();

    dreams.removeWhere((dream) => dream.id == id);

    await _saveDreams(dreams);
  }

  Future<Dream> updateCompletionStatus({
    required String dreamId,
    required bool isCompleted,
  }) async {
    final dreams = await getDreams();

    final index = dreams.indexWhere(
      (dream) => dream.id == dreamId,
    );

    if (index == -1) {
      throw Exception('Dream not found');
    }

    final updatedDream = dreams[index].copyWith(
      isCompleted: isCompleted,
      completedAt: isCompleted ? DateTime.now() : null,
      clearCompletedAt: !isCompleted,
      modifiedAt: DateTime.now(),
    );

    dreams[index] = updatedDream;

    await _saveDreams(dreams);

    return updatedDream;
  }

  Future<void> _saveDreams(List<Dream> dreams) async {
    final prefs = await SharedPreferences.getInstance();

    final rawDreams = dreams
        .map((dream) => jsonEncode(dream.toJson()))
        .toList();

    await prefs.setStringList(_storageKey, rawDreams);
  }

  Future<Dream> addCollaborator({
    required String dreamId,
    required String collaboratorUserId,
  }) async {
    final dreams = await getDreams();

    final index = dreams.indexWhere(
      (dream) => dream.id == dreamId,
    );

    if (index == -1) {
      throw Exception('Dream not found');
    }

    final dream = dreams[index];

    if (collaboratorUserId == dream.ownerUserId) {
      return dream;
    }

    if (dream.collaboratorUserIds.contains(collaboratorUserId)) {
      return dream;
    }

    final updatedDream = dream.copyWith(
      collaboratorUserIds: [
        ...dream.collaboratorUserIds,
        collaboratorUserId,
      ],
      modifiedAt: DateTime.now(),
    );

    dreams[index] = updatedDream;

    await _saveDreams(dreams);

    return updatedDream;
  }

  Future<Dream> removeCollaborator({
    required String dreamId,
    required String collaboratorUserId,
  }) async {
    final dreams = await getDreams();

    final index = dreams.indexWhere(
      (dream) => dream.id == dreamId,
    );

    if (index == -1) {
      throw Exception('Dream not found');
    }

    final dream = dreams[index];

    final updatedDream = dream.copyWith(
      collaboratorUserIds: dream.collaboratorUserIds
          .where((id) => id != collaboratorUserId)
          .toList(),
      modifiedAt: DateTime.now(),
    );

    dreams[index] = updatedDream;

    await _saveDreams(dreams);

    return updatedDream;
  }
}