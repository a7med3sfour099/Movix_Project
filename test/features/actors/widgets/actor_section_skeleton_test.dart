import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/actors/widgets/actor_card.dart';
import 'package:movixapp/features/actors/widgets/actor_section_skeleton.dart';

void main() {
  Widget createWidget() {
    return const MaterialApp(home: Scaffold(body: ActorSectionSkeleton()));
  }

  group('ActorSectionSkeleton', () {
    testWidgets('renders successfully', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.byType(ActorSectionSkeleton), findsOneWidget);
    });

    testWidgets('uses expected height', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(
        find.byWidgetPredicate(
          (widget) => widget is SizedBox && widget.height == 290,
        ),
        findsOneWidget,
      );
    });

    testWidgets('contains horizontal ListView', (tester) async {
      await tester.pumpWidget(createWidget());

      final listView = tester.widget<ListView>(find.byType(ListView));

      expect(listView.scrollDirection, Axis.horizontal);
    });

    testWidgets('displays three actor cards', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.byType(ActorCard), findsNWidgets(3));
    });

    testWidgets('makes actor cards non-interactive', (tester) async {
      await tester.pumpWidget(createWidget());

      final ignoredPointers = find.byWidgetPredicate(
        (widget) => widget is IgnorePointer && widget.ignoring,
      );

      expect(ignoredPointers, findsNWidgets(3));
    });
  });
}
