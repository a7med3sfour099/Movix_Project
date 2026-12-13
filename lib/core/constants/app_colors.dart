import 'package:flutter/material.dart';

// ================= DARK MODE =================
class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFF4EDEA3);

  // Background
  static const Color background = Color(0xFF0C1514);
  static const Color root = Color(0xFF08130F);
  static const Color onboardingGradientStart = Color(0xFF16352E);

  // Text
  static const Color secondary = Color(0xFFDBE5E2);
  static const Color tertiary = Color(0xFF7C8B85);
  static const Color mutedText = Color(0xFFB4C2BC);
  static const Color subtleText = Color(0xFF8B9B95);
  static const Color disabledText = Color(0xFF9AA8A2);

  // Surfaces
  static const Color quaternary = Color(0xFF0F1F1A);
  static const Color darkSurface = Color(0xFF0B1512);
  static const Color cardSurface = Color(0xFF1B2823);
  static const Color inputSurface = Color(0xFF13221C);
  static const Color highLight = Color(0xFF2A3D35);
  static const Color highlLight = highLight;

  static const Color inputFieldBackground = Color(0xFF102B27);

  // Stack
  static const Color stackBackground1 = Color(0xFF1C1B1B);
  static const Color stackBackground2 = Color(0xFF201F1F);
  static const Color stackBackground3 = Color(0xFF2A2A2A);

  // Borders
  static const Color border = Color(0xFF1E2E29);
  static const Color subtleBorder = Color(0xFF26322D);

  // Status
  static const Color danger = Color(0xFFE53935);
  static const Color dangerBackground = Color(0xFF331718);
  static const Color error = Color(0xFFFF0000);
  static const Color errorContainer = dangerBackground;
  static const Color onErrorContainer = Color(0xFFF2B8B5);
}

// ================= LIGHT MODE =================

class LightColors {
  LightColors._();

  // Brand
  static const Color primary = Color(0xFF087B58);
  static const Color secondaryBrand = Color(0xFF07936B);
  static const Color accent = Color(0xFF007D61);

  // Background
  static const Color background = Color(0xFFF6F9F7);
  static const Color root = Color(0xFFF6F9F7);
  static const Color onboardingGradientStart = Color(0xFF263A31);

  // Text
  static const Color secondary = Color(0xFF172B23);
  static const Color tertiary = Color(0xFF40584C);
  static const Color mutedText = Color(0xFF40584C);
  static const Color subtleText = Color(0xFF52695D);
  static const Color disabledText = Color(0xFFAFC2B6);

  // Surfaces
  static const Color quaternary = Color(0xFFF6F9F7);
  static const Color darkSurface = Color(0xFF263A31);
  static const Color cardSurface = Color(0xFFD5E3DA);
  static const Color inputSurface = Color(0xFFBDD5C7);
  static const Color highLight = Color(0xFFAFC2B6);
  static const Color highlLight = highLight;

  static const Color inputFieldBackground = Color(0xFFD0DED6);

  // Stack
  static const Color stackBackground1 = Color(0xFFF6F9F7);
  static const Color stackBackground2 = Color(0xFFBDD5C7);
  static const Color stackBackground3 = Color(0xFFD5E3DA);

  // Borders
  static const Color border = Color(0xFFD0DED6);
  static const Color subtleBorder = Color(0xFFBDD5C7);

  // Linear Gradient
  static const List<Color> linearGradientColors = [
    Color(0xFFF6F9F7),
    Color(0xFF263A31),
    Color(0xFF63756C),
    Color(0xFF63786D),
    Color(0xFFAFC2B6),
    Color(0xFFBDD5C7),
    Color(0xFFD5E3DA),
  ];

  // Status
  static const Color danger = Color(0xFFA83232);
  static const Color dangerBackground = Color(0xFFFCE8E6);
  static const Color error = danger;
  static const Color errorContainer = dangerBackground;
  static const Color onErrorContainer = Color(0xFF601410);
}
