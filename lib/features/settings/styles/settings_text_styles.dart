import 'package:flutter/material.dart';

class SettingsTextStyles {
  SettingsTextStyles._();

  static TextStyle sectionTitle(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      fontVariations: const [FontVariation('wget', 600)],
      height: 22 / 16,
      letterSpacing: 0.425,
      color: colors.onSurface,
    );
  }

  static TextStyle tileTitle(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      fontVariations: const [FontVariation('wget', 400)],
      height: 15 / 12,
      color: colors.onSurface,
    );
  }

  static const TextStyle logout = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    fontVariations: [FontVariation('wget', 700)],
    height: 15 / 12,
  );
}
