
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/Widgets/info_chip.dart';
import 'package:movixapp/core/constants/app_colors.dart';

void main() {
  group('InfoChip', () {
    testWidgets('renders text and optional icon', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            brightness: Brightness.dark,
            colorScheme: const ColorScheme.dark(
              primary: AppColors.primary,
            ),
          ),
          home: const Scaffold(
            body: InfoChip(
              text: 'Action',
              icon: Icons.movie,
            ),
          ),
        ),
      );

      expect(find.text('Action'), findsOneWidget);
      expect(find.byIcon(Icons.movie), findsOneWidget);
    });

    testWidgets('applies primary color when highlight is true', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            brightness: Brightness.dark,
            colorScheme: const ColorScheme.dark(
              primary: AppColors.primary,
            ),
          ),
          home: const Scaffold(
            body: InfoChip(
              text: 'HD',
              highlight: true,
            ),
          ),
        ),
      );

      final Text textWidget = tester.widget(find.text('HD'));
      expect(textWidget.style?.color, AppColors.primary);
    });

    testWidgets('applies secondary color when highlight is false', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            brightness: Brightness.dark,
            colorScheme: const ColorScheme.dark(
              primary: AppColors.primary,
            ),
          ),
          home: const Scaffold(
            body: InfoChip(
              text: 'HD',
              highlight: false,
            ),
          ),
        ),
      );

      final Text textWidget = tester.widget(find.text('HD'));
      expect(textWidget.style?.color, AppColors.secondary);
    });
  });
}
