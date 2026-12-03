import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/home/widgets/search_bar_field.dart';

void main() {
  group('CustomSearchBar', () {
    testWidgets('displays hint text', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomSearchBar(
              hint: 'Search movies',
              onChanged: (_) {},
              onSubmitted: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('Search movies'), findsOneWidget);
    });

    testWidgets('calls onChanged when text changes', (tester) async {
      String? changedValue;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomSearchBar(
              hint: 'Search',
              onChanged: (value) => changedValue = value,
              onSubmitted: (_) {},
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'Inception');

      expect(changedValue, 'Inception');
    });

    testWidgets('calls onSubmitted when search is submitted', (tester) async {
      String? submittedValue;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomSearchBar(
              hint: 'Search',
              onChanged: (_) {},
              onSubmitted: (value) => submittedValue = value,
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'Interstellar');
      await tester.testTextInput.receiveAction(TextInputAction.search);

      expect(submittedValue, 'Interstellar');
    });

    testWidgets('readOnly mode calls onTap', (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomSearchBar(
              hint: 'Search movies',
              onChanged: (_) {},
              onSubmitted: (_) {},
              readOnly: true,
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(TextField));

      expect(tapped, true);
    });

    testWidgets('uses provided controller', (tester) async {
      final controller = TextEditingController(text: 'Batman');

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomSearchBar(
              hint: 'Search',
              controller: controller,
              onChanged: (_) {},
              onSubmitted: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('Batman'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    });
  });
}
