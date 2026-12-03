import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/home/widgets/section_skeleton.dart';

void main() {
  Widget createWidget() {
    return const MaterialApp(home: Scaffold(body: SectionSkeleton()));
  }

  group('SectionSkeleton', () {
    testWidgets('renders successfully', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.byType(SectionSkeleton), findsOneWidget);
    });

    testWidgets('renders title and see more placeholders', (tester) async {
      await tester.pumpWidget(createWidget());

      final titlePlaceholder = find.byWidgetPredicate(
        (widget) =>
            widget is Container &&
            widget.constraints ==
                BoxConstraints.tightFor(width: 120, height: 20),
      );

      final seeMorePlaceholder = find.byWidgetPredicate(
        (widget) =>
            widget is Container &&
            widget.constraints ==
                BoxConstraints.tightFor(width: 60, height: 16),
      );

      expect(titlePlaceholder, findsOneWidget);
      expect(seeMorePlaceholder, findsOneWidget);
    });

    testWidgets('displays a horizontal list with four items', (tester) async {
      await tester.pumpWidget(createWidget());

      final listFinder = find.descendant(
        of: find.byType(SectionSkeleton),
        matching: find.byType(ListView),
      );

      final listView = tester.widget<ListView>(listFinder);

      expect(listView.scrollDirection, Axis.horizontal);
      expect(listView.childrenDelegate.estimatedChildCount, 7);
    });

    testWidgets('uses the expected list height and padding', (tester) async {
      await tester.pumpWidget(createWidget());

      final listHeight = find.byWidgetPredicate(
        (widget) => widget is SizedBox && widget.height == 240,
      );

      expect(listHeight, findsOneWidget);

      final listView = tester.widget<ListView>(
        find.descendant(
          of: find.byType(SectionSkeleton),
          matching: find.byType(ListView),
        ),
      );

      expect(listView.padding, const EdgeInsets.symmetric(horizontal: 16));
    });

    testWidgets('renders four poster placeholders with expected dimensions', (
      tester,
    ) async {
      await tester.pumpWidget(createWidget());

      final posters = find.byWidgetPredicate(
        (widget) =>
            widget is Container &&
            widget.constraints ==
                BoxConstraints.tightFor(width: 130, height: 195),
      );

      expect(posters, findsNWidgets(4));

      for (var i = 0; i < 4; i++) {
        expect(tester.getSize(posters.at(i)), const Size(130, 195));
      }
    });
  });
}
