import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:movixapp/features/settings/widgets/about_card.dart';

void main() {
  Widget createWidget({
    IconData? icon,
    String? leadingText,
    String title = 'About Movix',
    String content = 'A movie discovery application.',
  }) {
    return MaterialApp(
      home: Scaffold(
        body: AboutCard(
          icon: icon,
          leadingText: leadingText,
          title: title,
          content: content,
        ),
      ),
    );
  }

  group('AboutCard', () {
    testWidgets('displays the title in uppercase', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.text('ABOUT MOVIX'), findsOneWidget);
    });

    testWidgets('displays the content', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.text('A movie discovery application.'), findsOneWidget);
    });

    testWidgets('displays the provided icon', (tester) async {
      await tester.pumpWidget(createWidget(icon: Icons.info_outline));

      expect(find.byIcon(Icons.info_outline), findsOneWidget);
    });

    testWidgets('displays leadingText when provided', (tester) async {
      await tester.pumpWidget(createWidget(leadingText: 'V1'));

      expect(find.text('V1'), findsOneWidget);
    });

    testWidgets('does not display icon when leadingText is provided', (
      tester,
    ) async {
      await tester.pumpWidget(
        createWidget(icon: Icons.info_outline, leadingText: 'V1'),
      );

      expect(find.text('V1'), findsOneWidget);
      expect(find.byIcon(Icons.info_outline), findsNothing);
    });
  });
}
