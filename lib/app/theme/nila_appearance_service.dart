import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum NilaThemeMode {
  dark,
  light,
  system,
}

class NilaAppearanceService {
  NilaAppearanceService._();

  static final NilaAppearanceService instance = NilaAppearanceService._();
  static const _storageKey = 'nila_appearance_mode';

  final ValueNotifier<NilaThemeMode> mode =
      ValueNotifier<NilaThemeMode>(NilaThemeMode.dark);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    mode.value = switch (prefs.getString(_storageKey)) {
      'light' => NilaThemeMode.light,
      'system' => NilaThemeMode.system,
      _ => NilaThemeMode.dark,
    };
  }

  Future<void> setMode(NilaThemeMode value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, value.name);
    mode.value = value;
  }
}
