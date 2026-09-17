import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/dream_milestone.dart';

class DreamMilestoneService {
  static const String _storageKey = 'nila_dream_milestones';

  final Uuid _uuid = const Uuid();

  Future<List<DreamMilestone>> getMilestones(
    String dreamId,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    final rawMilestones =
        prefs.getStringList(_storageKey) ?? [];

    final milestones = <DreamMilestone>[];

    for (final raw in rawMilestones) {
      try {
        final json =
            jsonDecode(raw) as Map<String, dynamic>;

        final milestone =
            DreamMilestone.fromJson(json);

        if (milestone.dreamId == dreamId) {
          milestones.add(milestone);
        }
      } catch (_) {
        // Ignore invalid stored milestone entries.
      }
    }

    milestones.sort(
      (a, b) => a.createdAt.compareTo(b.createdAt),
    );

    return milestones;
  }

  Future<DreamMilestone> addMilestone({
    required String dreamId,
    required String title,
    required String description,
  }) async {
    final milestones = await _getAllMilestones();

    final now = DateTime.now();

    final milestone = DreamMilestone(
      id: _uuid.v4(),
      dreamId: dreamId,
      title: title.trim(),
      description: description.trim(),
      isCompleted: false,
      createdAt: now,
    );

    milestones.add(milestone);

    await _saveMilestones(milestones);

    return milestone;
  }

  Future<DreamMilestone> setCompleted({
    required String milestoneId,
    required bool isCompleted,
  }) async {
    final milestones = await _getAllMilestones();

    final index = milestones.indexWhere(
      (milestone) => milestone.id == milestoneId,
    );

    if (index == -1) {
      throw Exception('Milestone not found');
    }

    final now = DateTime.now();

    final updatedMilestone =
        milestones[index].copyWith(
      isCompleted: isCompleted,
      completedAt: isCompleted ? now : null,
      clearCompletedAt: !isCompleted,
    );

    milestones[index] = updatedMilestone;

    await _saveMilestones(milestones);

    return updatedMilestone;
  }

  Future<DreamMilestone> updateMilestone({
    required String milestoneId,
    required String title,
    required String description,
  }) async {
    final milestones = await _getAllMilestones();

    final index = milestones.indexWhere(
      (milestone) => milestone.id == milestoneId,
    );

    if (index == -1) {
      throw Exception('Milestone not found');
    }

    final existing = milestones[index];

    final updatedMilestone =
        DreamMilestone(
      id: existing.id,
      dreamId: existing.dreamId,
      title: title.trim(),
      description: description.trim(),
      isCompleted: existing.isCompleted,
      createdAt: existing.createdAt,
      completedAt: existing.completedAt,
    );

    milestones[index] = updatedMilestone;

    await _saveMilestones(milestones);

    return updatedMilestone;
  }

  Future<void> deleteMilestone(
    String milestoneId,
  ) async {
    final milestones = await _getAllMilestones();

    milestones.removeWhere(
      (milestone) => milestone.id == milestoneId,
    );

    await _saveMilestones(milestones);
  }

  Future<List<DreamMilestone>>
      _getAllMilestones() async {
    final prefs =
        await SharedPreferences.getInstance();

    final rawMilestones =
        prefs.getStringList(_storageKey) ?? [];

    final milestones = <DreamMilestone>[];

    for (final raw in rawMilestones) {
      try {
        final json =
            jsonDecode(raw) as Map<String, dynamic>;

        milestones.add(
          DreamMilestone.fromJson(json),
        );
      } catch (_) {
        // Ignore invalid stored entries.
      }
    }

    return milestones;
  }

  Future<void> _saveMilestones(
    List<DreamMilestone> milestones,
  ) async {
    final prefs =
        await SharedPreferences.getInstance();

    final rawMilestones = milestones
        .map(
          (milestone) =>
              jsonEncode(milestone.toJson()),
        )
        .toList();

    await prefs.setStringList(
      _storageKey,
      rawMilestones,
    );
  }
}