import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/home/widgets/explore_skeleton.dart';

void main() {
  Widget createWidget() {
    return const MaterialApp(home: Scaffold(body: ExploreSkeleton()));
  }

  group('ExploreSkeleton', () {
    testWidgets('renders successfully', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.byType(ExploreSkeleton), findsOneWidget);
    });

    testWidgets('renders placeholder with expected dimensions', (tester) async {
      await tester.pumpWidget(createWidget());

      final placeholder = find.descendant(
        of: find.byType(ExploreSkeleton),
        matching: find.byType(Container),
      );

      expect(placeholder, findsOneWidget);
      expect(tester.getSize(placeholder), const Size(80, 12));
    });

    testWidgets('uses rounded corners for placeholder', (tester) async {
      await tester.pumpWidget(createWidget());

      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(ExploreSkeleton),
          matching: find.byType(Container),
        ),
      );

      final decoration = container.decoration as BoxDecoration;

      expect(decoration.borderRadius, BorderRadius.circular(4));
    });
  });
}
