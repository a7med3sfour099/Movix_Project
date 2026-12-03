import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/features/actors/data/actor.dart';
import 'package:movixapp/features/actors/widgets/actor_card.dart';

void main() {
  const testActor = Actor(
    id: 123,
    name: 'Tom Hanks',
    department: 'Acting',
    gender: 2,
    popularity: 50.5,
    knownFor: ['Forrest Gump', 'Cast Away'],
  );

  Widget buildTestWidget({
    Actor actor = testActor,
    double width = 150,
    VoidCallback? onTap,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            child: ActorCard(actor: actor, width: width, onTap: onTap),
          ),
        ),
      ),
    );
  }

  group('ActorCard', () {
    testWidgets('displays actor name', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.text('Tom Hanks'), findsOneWidget);
    });

    testWidgets('displays the first knownFor item', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.text('Forrest Gump'), findsOneWidget);
    });

    testWidgets('displays Actor when knownFor is empty', (tester) async {
      const actor = Actor(
        id: 1,
        name: 'Unknown Actor',
        department: 'Acting',
        gender: 0,
        popularity: 0,
        knownFor: [],
      );

      await tester.pumpWidget(buildTestWidget(actor: actor));

      expect(find.text('Actor'), findsOneWidget);
    });

    testWidgets('displays placeholder when image is null', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(
        find.descendant(
          of: find.byType(ActorCard),
          matching: find.byIcon(Symbols.person),
        ),
        findsOneWidget,
      );
    });

    testWidgets('calls onTap when actor name is tapped', (tester) async {
      var tapped = false;

      await tester.pumpWidget(buildTestWidget(onTap: () => tapped = true));

      await tester.tap(find.text('Tom Hanks'));
      await tester.pump();

      expect(tapped, isTrue);
    });

    testWidgets('uses the provided width', (tester) async {
      await tester.pumpWidget(buildTestWidget(width: 200));

      final sizedBox = tester.widget<SizedBox>(
        find.descendant(
          of: find.byType(ActorCard),
          matching: find.byWidgetPredicate(
            (widget) => widget is SizedBox && widget.width == 200,
          ),
        ),
      );

      expect(sizedBox.width, 200);
    });
  });
}
