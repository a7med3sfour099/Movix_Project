
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/features/actors/widgets/filter_chip.dart';

void main() {
  group('ActorsFilterChip', () {
    testWidgets('displays the label', (tester) async {
      await tester.pumpWidget(createWidget(
        const ActorsFilterChip(
          label: 'Popular',
          onTap: _emptyCallback,
        ),
      ));

      expect(find.text('Popular'), findsOneWidget);
    });

    testWidgets('calls onTap when tapped', (tester) async {
      var tapped = false;

      await tester.pumpWidget(createWidget(
        ActorsFilterChip(
          label: 'Popular',
          onTap: () => tapped = true,
        ),
      ));

      await tester.tap(find.byType(ActorsFilterChip));

      expect(tapped, isTrue);
    });

    testWidgets('does not display an icon when icon is null', (tester) async {
      await tester.pumpWidget(createWidget(
        const ActorsFilterChip(
          label: 'Popular',
          onTap: _emptyCallback,
        ),
      ));

      expect(find.byType(Icon), findsNothing);
    });

    testWidgets('displays the provided icon', (tester) async {
      await tester.pumpWidget(createWidget(
        const ActorsFilterChip(
          label: 'Popular',
          icon: Icons.filter_list,
          onTap: _emptyCallback,
        ),
      ));

      expect(find.byIcon(Icons.filter_list), findsOneWidget);
    });

    testWidgets('uses dark primary color when selected', (tester) async {
      await tester.pumpWidget(createWidget(
        const ActorsFilterChip(
          label: 'Popular',
          selected: true,
          onTap: _emptyCallback,
        ),
      ));

      final container = getChipContainer(tester);
      final decoration = container.decoration as BoxDecoration;

      expect(decoration.color, AppColors.primary);
    });

    testWidgets('uses light primary color when selected', (tester) async {
      await tester.pumpWidget(createWidget(
        const ActorsFilterChip(
          label: 'Popular',
          selected: true,
          onTap: _emptyCallback,
        ),
        themeMode: ThemeMode.light,
      ));

      final container = getChipContainer(tester);
      final decoration = container.decoration as BoxDecoration;

      expect(decoration.color, LightColors.primary);
    });

    testWidgets('uses dark primary border color when highlighted', (
      tester,
    ) async {
      await tester.pumpWidget(createWidget(
        const ActorsFilterChip(
          label: 'Popular',
          highlighted: true,
          onTap: _emptyCallback,
        ),
      ));

      final container = getChipContainer(tester);
      final decoration = container.decoration as BoxDecoration;
      final border = decoration.border as Border;

      expect(border.top.color, AppColors.primary);
    });

    testWidgets('uses light primary border color when highlighted', (
      tester,
    ) async {
      await tester.pumpWidget(createWidget(
        const ActorsFilterChip(
          label: 'Popular',
          highlighted: true,
          onTap: _emptyCallback,
        ),
        themeMode: ThemeMode.light,
      ));

      final container = getChipContainer(tester);
      final decoration = container.decoration as BoxDecoration;
      final border = decoration.border as Border;

      expect(border.top.color, LightColors.primary);
    });
  });
}

Widget createWidget(
  Widget child, {
  ThemeMode themeMode = ThemeMode.dark,
}) {
  return MaterialApp(
    theme: ThemeData(
      colorScheme: ColorScheme.light(
        primary: LightColors.primary,
      ),
    ),
    darkTheme: ThemeData(
      colorScheme: ColorScheme.dark(
        primary: AppColors.primary,
      ),
    ),
    themeMode: themeMode,
    home: Scaffold(body: child),
  );
}

Container getChipContainer(WidgetTester tester) {
  return tester.widget<Container>(
    find.descendant(
      of: find.byType(ActorsFilterChip),
      matching: find.byType(Container),
    ),
  );
}

void _emptyCallback() {}
