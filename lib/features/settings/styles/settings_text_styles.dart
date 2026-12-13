
import 'package:flutter/material.dart';
import 'package:movixapp/core/constants/app_colors.dart';

class SettingsTextStyles {
  SettingsTextStyles._();

  static TextStyle sectionTitle(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      fontVariations: const [FontVariation('wget', 600)],
      height: 22 / 16,
      letterSpacing: 0.425,
      color: isDark ? AppColors.secondary : LightColors.secondary,
    );
  }

  static TextStyle tileTitle(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      fontVariations: const [FontVariation('wget', 400)],
      height: 15 / 12,
      color: isDark ? const Color(0xFFF3FFFC) : LightColors.secondary,
    );
  }

  static const TextStyle logout = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    fontVariations: [FontVariation('wget', 700)],
    height: 15 / 12,
    color: AppColors.danger,
  );
}
