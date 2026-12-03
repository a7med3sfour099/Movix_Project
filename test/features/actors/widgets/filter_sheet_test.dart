import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/actors/widgets/filter_sheet.dart';

void main() {
  const options = {'popular': 'Popular', 'name': 'Name', 'rating': 'Rating'};

  Widget createWidget({
    String selected = 'popular',
    ValueChanged<String>? onSelected,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) {
            return ElevatedButton(
              onPressed: () {
                showFilterSheet<String>(
                  context: context,
                  title: 'Sort By',
                  options: options,
                  selected: selected,
                  onSelected: onSelected ?? (_) {},
                );
              },
              child: const Text('Open Filter'),
            );
          },
        ),
      ),
    );
  }

  group('FilterSheet', () {
    testWidgets('opens bottom sheet', (tester) async {
      await tester.pumpWidget(createWidget());

      await tester.tap(find.text('Open Filter'));
      await tester.pumpAndSettle();

      expect(find.text('Sort By'), findsOneWidget);
    });

    testWidgets('displays all options', (tester) async {
      await tester.pumpWidget(createWidget());

      await tester.tap(find.text('Open Filter'));
      await tester.pumpAndSettle();

      expect(find.text('Popular'), findsOneWidget);
      expect(find.text('Name'), findsOneWidget);
      expect(find.text('Rating'), findsOneWidget);
    });

    testWidgets('marks selected option with check icon', (tester) async {
      await tester.pumpWidget(createWidget());

      await tester.tap(find.text('Open Filter'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.check), findsNothing);
      expect(find.byIcon(Icons.close), findsNothing);

      expect(
        find.byWidgetPredicate(
          (widget) => widget is Icon && widget.color != null,
        ),
        findsOneWidget,
      );
    });

    testWidgets('calls onSelected when option is tapped', (tester) async {
      String? selectedValue;

      await tester.pumpWidget(
        createWidget(onSelected: (value) => selectedValue = value),
      );

      await tester.tap(find.text('Open Filter'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Name'));
      await tester.pumpAndSettle();

      expect(selectedValue, 'name');
      expect(find.text('Sort By'), findsNothing);
    });
  });
}
