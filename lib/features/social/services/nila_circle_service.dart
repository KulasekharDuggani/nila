import 'package:uuid/uuid.dart';

import '../models/nila_circle.dart';
import '../models/nila_connection.dart';
import 'nila_circle_storage_service.dart';
import 'nila_identity_service.dart';

class NilaCircleService {
  final NilaCircleStorageService _storage;
  final NilaIdentityService _identityService;

  final Uuid _uuid = const Uuid();

  NilaCircleService({
    NilaCircleStorageService? storage,
    NilaIdentityService? identityService,
  })  : _storage = storage ?? NilaCircleStorageService(),
        _identityService = identityService ?? NilaIdentityService();

  /// Returns all locally stored Circles.
  Future<List<NilaCircle>> getCircles() {
    return _storage.getCircles();
  }

  /// Returns the Circle connected to a specific NILA connection.
  Future<NilaCircle?> getCircleByConnectionId(
    String connectionId,
  ) async {
    final circles = await _storage.getCircles();

    for (final circle in circles) {
      if (circle.connectionId == connectionId) {
        return circle;
      }
    }

    return null;
  }

  /// Creates a Circle from an accepted NILA connection.
  ///
  /// A Circle can only be created for an accepted connection.
  Future<NilaCircle?> createCircle({
    required NilaConnection connection,
    String name = 'Circle',
  }) async {
    if (connection.status != NilaConnectionStatus.accepted) {
      return null;
    }

    final existing = await getCircleByConnectionId(connection.id);

    if (existing != null) {
      return existing;
    }

    final now = DateTime.now();

    final circle = NilaCircle(
      id: _uuid.v4(),
      connectionId: connection.id,
      participantUserIds: [
        connection.requesterUserId,
        connection.recipientUserId,
      ],
      name: name.trim().isEmpty ? 'Circle' : name.trim(),
      createdAt: now,
      lastPulseAt: null,
      activeDates: [],
    );

    final circles = await _storage.getCircles();

    circles.insert(0, circle);

    await _storage.saveCircles(circles);

    return circle;
  }

  /// Changes the name of an existing Circle.
  Future<NilaCircle?> renameCircle({
    required String circleId,
    required String name,
  }) async {
    final circles = await _storage.getCircles();

    final index = circles.indexWhere(
      (circle) => circle.id == circleId,
    );

    if (index == -1) {
      return null;
    }

    final trimmedName = name.trim();

    if (trimmedName.isEmpty) {
      return null;
    }

    final updated = circles[index].copyWith(
      name: trimmedName,
    );

    circles[index] = updated;

    await _storage.saveCircles(circles);

    return updated;
  }

  /// Records today's Pulse activity for a Circle.
  ///
  /// Calling this multiple times on the same day does not
  /// create duplicate dates.
  Future<NilaCircle?> recordPulse(
    String circleId,
  ) async {
    final circles = await _storage.getCircles();

    final index = circles.indexWhere(
      (circle) => circle.id == circleId,
    );

    if (index == -1) {
      return null;
    }

    final circle = circles[index];

    final today = _dateKey(DateTime.now());

    final activeDates = List<String>.from(
      circle.activeDates,
    );

    if (!activeDates.contains(today)) {
      activeDates.add(today);
      activeDates.sort();
    }

    final updated = circle.copyWith(
      lastPulseAt: DateTime.now(),
      activeDates: activeDates,
    );

    circles[index] = updated;

    await _storage.saveCircles(circles);

    return updated;
  }

  /// Returns true when this Circle has activity recorded today.
  Future<bool> isActiveToday(
    String circleId,
  ) async {
    final circle = await getCircleById(circleId);

    if (circle == null) {
      return false;
    }

    final today = _dateKey(DateTime.now());

    return circle.activeDates.contains(today);
  }

  /// Returns a Circle by its ID.
  Future<NilaCircle?> getCircleById(
    String circleId,
  ) async {
    final circles = await _storage.getCircles();

    for (final circle in circles) {
      if (circle.id == circleId) {
        return circle;
      }
    }

    return null;
  }

  /// Calculates the current consecutive-day Circle.
  ///
  /// Example:
  /// 2026-09-16
  /// 2026-09-17
  /// 2026-09-18
  ///
  /// returns 3.
  int getCurrentCircleDays(
    NilaCircle circle,
  ) {
    if (circle.activeDates.isEmpty) {
      return 0;
    }

    final dates = circle.activeDates
        .map(_parseDateKey)
        .toList()
      ..sort();

    final today = _dateOnly(DateTime.now());

    final latest = dates.last;

    // If the most recent activity is older than yesterday,
    // the current Circle has ended.
    final difference = today.difference(latest).inDays;

    if (difference > 1) {
      return 0;
    }

    var streak = 1;
    var current = latest;

    for (var index = dates.length - 2; index >= 0; index--) {
      final previous = dates[index];

      if (current.difference(previous).inDays == 1) {
        streak++;
        current = previous;
      } else {
        break;
      }
    }

    return streak;
  }

  /// Calculates the longest consecutive-day Circle
  /// in the complete activity history.
  int getLongestCircleDays(
    NilaCircle circle,
  ) {
    if (circle.activeDates.isEmpty) {
      return 0;
    }

    final dates = circle.activeDates
        .map(_parseDateKey)
        .toList()
      ..sort();

    var longest = 1;
    var currentStreak = 1;

    for (var index = 1; index < dates.length; index++) {
      final difference =
          dates[index].difference(dates[index - 1]).inDays;

      if (difference == 1) {
        currentStreak++;
      } else {
        currentStreak = 1;
      }

      if (currentStreak > longest) {
        longest = currentStreak;
      }
    }

    return longest;
  }

  /// Deletes a Circle.
  Future<void> deleteCircle(
    String circleId,
  ) async {
    final circles = await _storage.getCircles();

    circles.removeWhere(
      (circle) => circle.id == circleId,
    );

    await _storage.saveCircles(circles);
  }

  /// Returns the persistent local user ID of this NILA installation.
  Future<String> getCurrentUserId() {
    return _identityService.getOrCreateUserId();
  }

  String _dateKey(DateTime date) {
    final local = _dateOnly(date);

    final year = local.year.toString().padLeft(4, '0');
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  DateTime _parseDateKey(String value) {
    final parts = value.split('-');

    if (parts.length != 3) {
      throw FormatException(
        'Invalid Circle date: $value',
      );
    }

    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  DateTime _dateOnly(DateTime date) {
    return DateTime(
      date.year,
      date.month,
      date.day,
    );
  }
}