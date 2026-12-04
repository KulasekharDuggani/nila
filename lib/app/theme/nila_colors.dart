import 'package:flutter/material.dart';

class NilaColors {
  NilaColors._();

  static Brightness _brightness = Brightness.dark;

  static void setBrightness(Brightness brightness) {
    _brightness = brightness;
  }

  static bool get _isDark => _brightness == Brightness.dark;

  static Color get background =>
      _isDark ? const Color(0xFF080B10) : const Color(0xFFF5F7FA);
  static Color get surface =>
      _isDark ? const Color(0xFF11161D) : const Color(0xFFFFFFFF);
  static Color get surfaceElevated =>
      _isDark ? const Color(0xFF181E27) : const Color(0xFFE8EDF4);

  static Color get primaryBlue =>
      _isDark ? const Color(0xFF2979FF) : const Color(0xFF1F66D5);
  static Color get blueSoft =>
      _isDark ? const Color(0xFF3D8BFF) : const Color(0xFF256DCA);
  static Color get safetyGreen =>
      _isDark ? const Color(0xFF35C759) : const Color(0xFF1B873B);

  static Color get textPrimary =>
      _isDark ? const Color(0xFFF5F7FA) : const Color(0xFF17202B);
  static Color get textSecondary =>
      _isDark ? const Color(0xFFA8B0BC) : const Color(0xFF495666);
  static Color get textMuted =>
      _isDark ? const Color(0xFF6F7885) : const Color(0xFF697586);
}