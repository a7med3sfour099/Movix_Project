import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/actors/widgets/actor_profile_skeleton.dart';

void main() {
  Widget createWidget() {
    return const MaterialApp(home: Scaffold(body: ActorProfileSkeleton()));
  }

  group('ActorProfileSkeleton', () {
    testWidgets('renders successfully', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.byType(ActorProfileSkeleton), findsOneWidget);
    });

    testWidgets('contains a scrollable ListView', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.byType(ListView), findsOneWidget);
    });

    testWidgets('displays actor statistics placeholders', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.text('Age'), findsOneWidget);
      expect(find.text('Born'), findsOneWidget);
      expect(find.text('Birthplace'), findsOneWidget);
    });

    testWidgets('displays placeholder statistic values', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.text('35 Years'), findsOneWidget);
      expect(find.text('January 01, 1990'), findsOneWidget);
      expect(find.text('Los Angeles, CA'), findsOneWidget);
    });

    testWidgets('uses expected hero placeholder height', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(
        find.byWidgetPredicate(
          (widget) => widget is SizedBox && widget.height == 440,
        ),
        findsOneWidget,
      );
    });

    testWidgets('displays three tab placeholders', (tester) async {
      await tester.pumpWidget(createWidget());

      final tabs = find.byWidgetPredicate(
        (widget) =>
            widget is Container &&
            widget.constraints?.maxWidth == 80 &&
            widget.constraints?.maxHeight == 20,
      );

      expect(tabs, findsNWidgets(3));
    });
  });
}
