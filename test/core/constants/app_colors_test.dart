import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/constants/app_colors.dart';

void main() {
  group('AppColors - Dark Mode', () {
    test('should expose the correct brand and background colors', () {
      expect(AppColors.primary, const Color(0xFF4EDEA3));
      expect(AppColors.background, const Color(0xFF0C1514));
      expect(AppColors.root, const Color(0xFF08130F));
      expect(AppColors.onboardingGradientStart, const Color(0xFF16352E));
    });

    test('should expose the correct text colors', () {
      expect(AppColors.secondary, const Color(0xFFDBE5E2));
      expect(AppColors.tertiary, const Color(0xFF7C8B85));
      expect(AppColors.mutedText, const Color(0xFFB4C2BC));
      expect(AppColors.subtleText, const Color(0xFF8B9B95));
      expect(AppColors.disabledText, const Color(0xFF9AA8A2));
    });

    test('should expose the correct surface colors', () {
      expect(AppColors.quaternary, const Color(0xFF0F1F1A));
      expect(AppColors.darkSurface, const Color(0xFF0B1512));
      expect(AppColors.cardSurface, const Color(0xFF1B2823));
      expect(AppColors.inputSurface, const Color(0xFF13221C));
      expect(AppColors.inputFieldBackground, const Color(0xFF102B27));
    });

    test('highlLight should be an alias of highLight', () {
      expect(AppColors.highlLight, AppColors.highLight);
    });

    test('should expose the correct stack and border colors', () {
      expect(AppColors.stackBackground1, const Color(0xFF1C1B1B));
      expect(AppColors.stackBackground2, const Color(0xFF201F1F));
      expect(AppColors.stackBackground3, const Color(0xFF2A2A2A));
      expect(AppColors.border, const Color(0xFF1E2E29));
      expect(AppColors.subtleBorder, const Color(0xFF26322D));
    });

    test('should expose the correct status colors', () {
      expect(AppColors.danger, const Color(0xFFE53935));
      expect(AppColors.dangerBackground, const Color(0xFF331718));
      expect(AppColors.error, const Color(0xFFFF0000));
      expect(AppColors.errorContainer, AppColors.dangerBackground);
      expect(AppColors.onErrorContainer, const Color(0xFFF2B8B5));
    });
  });

  group('LightColors - Light Mode', () {
    test('should expose the correct brand and background colors', () {
      expect(LightColors.primary, const Color(0xFF087B58));
      expect(LightColors.secondaryBrand, const Color(0xFF07936B));
      expect(LightColors.accent, const Color(0xFF007D61));
      expect(LightColors.background, const Color(0xFFF6F9F7));
      expect(LightColors.root, LightColors.background);
      expect(LightColors.onboardingGradientStart, const Color(0xFF263A31));
    });

    test('should expose the correct text colors', () {
      expect(LightColors.secondary, const Color(0xFF172B23));
      expect(LightColors.tertiary, const Color(0xFF40584C));
      expect(LightColors.mutedText, LightColors.tertiary);
      expect(LightColors.subtleText, const Color(0xFF52695D));
      expect(LightColors.disabledText, const Color(0xFFAFC2B6));
    });

    test('should expose the correct surface colors', () {
      expect(LightColors.quaternary, LightColors.background);
      expect(LightColors.darkSurface, const Color(0xFF263A31));
      expect(LightColors.cardSurface, const Color(0xFFD5E3DA));
      expect(LightColors.inputSurface, const Color(0xFFBDD5C7));
      expect(LightColors.inputFieldBackground, const Color(0xFFD0DED6));
    });

    test('highlLight should be an alias of highLight', () {
      expect(LightColors.highlLight, LightColors.highLight);
    });

    test('should expose the correct stack and border colors', () {
      expect(LightColors.stackBackground1, const Color(0xFFF6F9F7));
      expect(LightColors.stackBackground2, const Color(0xFFBDD5C7));
      expect(LightColors.stackBackground3, const Color(0xFFD5E3DA));
      expect(LightColors.border, const Color(0xFFD0DED6));
      expect(LightColors.subtleBorder, const Color(0xFFBDD5C7));
    });

    test('should expose the correct gradient colors', () {
      expect(LightColors.linearGradientColors, hasLength(7));

      expect(
        LightColors.linearGradientColors,
        equals([
          const Color(0xFFF6F9F7),
          const Color(0xFF263A31),
          const Color(0xFF63756C),
          const Color(0xFF63786D),
          const Color(0xFFAFC2B6),
          const Color(0xFFBDD5C7),
          const Color(0xFFD5E3DA),
        ]),
      );
    });

    test('should expose the correct status colors', () {
      expect(LightColors.danger, const Color(0xFFA83232));
      expect(LightColors.dangerBackground, const Color(0xFFFCE8E6));
      expect(LightColors.error, LightColors.danger);
      expect(LightColors.errorContainer, LightColors.dangerBackground);
      expect(LightColors.onErrorContainer, const Color(0xFF601410));
    });
  });
}
