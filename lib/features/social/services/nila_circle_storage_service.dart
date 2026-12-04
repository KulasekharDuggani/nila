import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/nila_circle.dart';

class NilaCircleStorageService {
  static const String _circlesKey = 'nila_circles';

  Future<List<NilaCircle>> getCircles() async {
    final prefs = await SharedPreferences.getInstance();

    final raw = prefs.getString(_circlesKey);

    if (raw == null || raw.isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(raw);

      if (decoded is List) {
        return decoded
            .map(
              (item) => NilaCircle.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .toList();
      }
    } catch (_) {
      // Return an empty list if stored data is invalid.
    }

    return [];
  }

  Future<void> saveCircles(
    List<NilaCircle> circles,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _circlesKey,
      jsonEncode(
        circles.map((circle) => circle.toJson()).toList(),
      ),
    );
  }

  Future<void> clearCircles() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_circlesKey);
  }
}