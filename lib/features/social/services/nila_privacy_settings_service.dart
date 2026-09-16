import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/nila_privacy_settings.dart';

class NilaPrivacySettingsService {
  static const String _settingsKey = 'nila_privacy_settings';

  Future<NilaPrivacySettings> getSettings() async {
    final prefs = await SharedPreferences.getInstance();

    final rawSettings = prefs.getString(_settingsKey);

    if (rawSettings == null || rawSettings.isEmpty) {
      return const NilaPrivacySettings();
    }

    try {
      final decoded = jsonDecode(rawSettings);

      if (decoded is Map<String, dynamic>) {
        return NilaPrivacySettings.fromJson(decoded);
      }
    } catch (_) {
      // Return safe defaults if stored data is invalid.
    }

    return const NilaPrivacySettings();
  }

  Future<void> saveSettings(
    NilaPrivacySettings settings,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _settingsKey,
      jsonEncode(settings.toJson()),
    );
  }

  Future<void> resetSettings() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_settingsKey);
  }
}