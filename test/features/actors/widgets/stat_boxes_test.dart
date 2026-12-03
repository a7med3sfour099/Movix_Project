import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/actors/widgets/stat_boxes.dart';

void main() {
  group('StatBoxes', () {
    testWidgets('displays all labels and values', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StatBoxes(
              stats: [
                ('Age', '68'),
                ('Birthday', 'July 9, 1956'),
                ('Birthplace', 'California, USA'),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Age'), findsOneWidget);
      expect(find.text('68'), findsOneWidget);
      expect(find.text('Birthday'), findsOneWidget);
      expect(find.text('July 9, 1956'), findsOneWidget);
      expect(find.text('Birthplace'), findsOneWidget);
      expect(find.text('California, USA'), findsOneWidget);
    });

    testWidgets('displays dash when value is empty', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: StatBoxes(stats: [('Age', '')])),
        ),
      );

      expect(find.text('Age'), findsOneWidget);
      expect(find.text('-'), findsOneWidget);
    });

    testWidgets('creates one box for each stat', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StatBoxes(
              stats: [('Age', '30'), ('Height', '180 cm'), ('Weight', '75 kg')],
            ),
          ),
        ),
      );

      // Each stat is displayed inside a Container.
      expect(
        find.descendant(
          of: find.byType(StatBoxes),
          matching: find.byType(Container),
        ),
        findsNWidgets(3),
      );
    });

    testWidgets('handles an empty stats list', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: StatBoxes(stats: [])),
        ),
      );

      expect(find.byType(StatBoxes), findsOneWidget);
      expect(find.byType(Container), findsNothing);
      expect(find.byType(Text), findsNothing);
    });
  });
}
