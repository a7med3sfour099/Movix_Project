import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/settings/widgets/settings_tile.dart';

void main() {
  Widget createWidget({
    String title = 'Test Setting',
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: SettingsTile(title: title, trailing: trailing, onTap: onTap),
      ),
    );
  }

  group('SettingsTile', () {
    testWidgets('displays the title', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.text('Test Setting'), findsOneWidget);
    });

    testWidgets('displays default trailing icon', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
    });

    testWidgets('displays custom trailing widget', (tester) async {
      await tester.pumpWidget(
        createWidget(trailing: const Icon(Icons.settings)),
      );

      expect(find.byIcon(Icons.settings), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
    });

    testWidgets('calls onTap when tapped', (tester) async {
      var tapped = false;

      await tester.pumpWidget(createWidget(onTap: () => tapped = true));

      await tester.tap(find.byType(SettingsTile));

      expect(tapped, isTrue);
    });

    testWidgets('does not throw when onTap is null', (tester) async {
      await tester.pumpWidget(createWidget());

      await tester.tap(find.byType(SettingsTile));

      expect(tester.takeException(), isNull);
    });
  });
}
