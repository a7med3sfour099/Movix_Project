import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/auth/widgets/custom_snackbar.dart';

void main() {
  Widget createWidget({required String message, bool isError = false}) {
    return MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) {
            return ElevatedButton(
              onPressed: () {
                showCustomSnackBar(context, message: message, isError: isError);
              },
              child: const Text('Show Snackbar'),
            );
          },
        ),
      ),
    );
  }

  group('CustomSnackBar', () {
    testWidgets('displays the provided message', (tester) async {
      await tester.pumpWidget(createWidget(message: 'Operation successful'));

      await tester.tap(find.text('Show Snackbar'));
      await tester.pump();

      expect(find.text('Operation successful'), findsOneWidget);
    });

    testWidgets('uses primary color for success message', (tester) async {
      await tester.pumpWidget(createWidget(message: 'Success'));

      await tester.tap(find.text('Show Snackbar'));
      await tester.pump();

      final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));

      expect(snackBar.backgroundColor, isNot(Colors.redAccent));
    });

    testWidgets('uses red accent color for error message', (tester) async {
      await tester.pumpWidget(
        createWidget(message: 'Something went wrong', isError: true),
      );

      await tester.tap(find.text('Show Snackbar'));
      await tester.pump();

      final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));

      expect(snackBar.backgroundColor, Colors.redAccent);
    });

    testWidgets('uses floating behavior', (tester) async {
      await tester.pumpWidget(createWidget(message: 'Test message'));

      await tester.tap(find.text('Show Snackbar'));
      await tester.pump();

      final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));

      expect(snackBar.behavior, SnackBarBehavior.floating);
    });
  });
}
