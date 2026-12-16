import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/settings/styles/settings_text_styles.dart';

void main() {
  group('SettingsTextStyles', () {
    testWidgets('sectionTitle returns the correct style', (tester) async {
      late TextStyle result;

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            colorScheme: const ColorScheme.light(
              onSurface: Colors.black,
            ),
          ),
          home: Builder(
            builder: (context) {
              result = SettingsTextStyles.sectionTitle(context);
              return const SizedBox();
            },
          ),
        ),
      );

      expect(result.fontSize, 20);
      expect(result.fontWeight, FontWeight.w600);
      expect(result.fontVariations, [const FontVariation('wget', 600)]);
      expect(result.height, 22 / 16);
      expect(result.letterSpacing, 0.425);
      expect(result.color, Colors.black);
    });

    testWidgets('tileTitle returns the correct style', (tester) async {
      late TextStyle result;

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            colorScheme: const ColorScheme.light(
              onSurface: Colors.black,
            ),
          ),
          home: Builder(
            builder: (context) {
              result = SettingsTextStyles.tileTitle(context);
              return const SizedBox();
            },
          ),
        ),
      );

      expect(result.fontSize, 14);
      expect(result.fontWeight, FontWeight.w400);
      expect(result.fontVariations, [const FontVariation('wget', 400)]);
      expect(result.height, 15 / 12);
      expect(result.color, Colors.black);
      expect(result.letterSpacing, isNull);
    });

    test('logout returns the correct constant style', () {
      const result = SettingsTextStyles.logout;

      expect(result.fontSize, 14);
      expect(result.fontWeight, FontWeight.w700);
      expect(result.fontVariations, [const FontVariation('wget', 700)]);
      expect(result.height, 15 / 12);
    });

    testWidgets('sectionTitle responds to the active theme', (tester) async {
      late TextStyle result;

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            colorScheme: const ColorScheme.dark(
              onSurface: Colors.white,
            ),
          ),
          home: Builder(
            builder: (context) {
              result = SettingsTextStyles.sectionTitle(context);
              return const SizedBox();
            },
          ),
        ),
      );

      expect(result.color, Colors.white);
    });

    testWidgets('tileTitle responds to the active theme', (tester) async {
      late TextStyle result;

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            colorScheme: const ColorScheme.dark(
              onSurface: Colors.white,
            ),
          ),
          home: Builder(
            builder: (context) {
              result = SettingsTextStyles.tileTitle(context);
              return const SizedBox();
            },
          ),
        ),
      );

      expect(result.color, Colors.white);
    });
  });
}
