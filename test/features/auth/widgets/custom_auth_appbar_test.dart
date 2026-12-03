import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/auth/widgets/custom_auth_appbar.dart';

void main() {
  Widget createWidget({
    String title = 'Login',
    bool? back,
    VoidCallback? onPressed,
  }) {
    return MaterialApp(
      home: Scaffold(
        appBar: CustomAppbar(title: title, back: back, onPressed: onPressed),
        body: const SizedBox(),
      ),
    );
  }

  group('CustomAppbar', () {
    testWidgets('displays the provided title', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.text('Login'), findsOneWidget);
    });

    testWidgets('has the expected preferred size', (tester) async {
      const appBar = CustomAppbar(title: 'Login');

      expect(appBar.preferredSize, const Size.fromHeight(60));
    });

    testWidgets('does not display back button by default', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.byIcon(Icons.arrow_back), findsNothing);
    });

    testWidgets('displays back button when back is true', (tester) async {
      await tester.pumpWidget(createWidget(back: true));

      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
    });

    testWidgets('calls custom callback when back button is tapped', (
      tester,
    ) async {
      bool wasPressed = false;

      await tester.pumpWidget(
        createWidget(back: true, onPressed: () => wasPressed = true),
      );

      await tester.tap(find.byIcon(Icons.arrow_back));

      expect(wasPressed, isTrue);
    });
  });
}
