import 'package:flutter/material.dart';
import 'nila_colors.dart';

class NilaTextStyles {
  NilaTextStyles._();

  static TextStyle get appTitle => TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.5,
    color: NilaColors.textPrimary,
  );

  static TextStyle get greeting => TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.2,
    color: NilaColors.textPrimary,
  );

  static TextStyle get sectionTitle => TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: NilaColors.textPrimary,
  );

  static TextStyle get body => TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: NilaColors.textSecondary,
  );

  static TextStyle get caption => TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: NilaColors.textMuted,
  );

  static TextStyle get button => TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: NilaColors.textPrimary,
  );
}