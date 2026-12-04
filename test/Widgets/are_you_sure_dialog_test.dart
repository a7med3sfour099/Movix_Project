import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/Widgets/are_you_sure_dialog.dart';

void main() {
  Widget createWidget({
    required String title,
    required String description,
    required IconData icon,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: AreYouSureDialog(
          title: title,
          description: description,
          icon: icon,
          onConfirm: onConfirm,
          onCancel: onCancel,
        ),
      ),
    );
  }

  group('AreYouSureDialog', () {
    testWidgets('renders title, description and icons', (tester) async {
      await tester.pumpWidget(
        createWidget(
          title: 'Log Out Confirmation',
          description: 'Are you sure you want to log out?',
          icon: Icons.warning_amber_rounded,
        ),
      );

      expect(find.text('Log Out Confirmation'), findsOneWidget);
      expect(find.text('Are you sure you want to log out?'), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
      expect(find.text('Log out'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
    });

    testWidgets('triggers onConfirm callback when confirm button is pressed', (tester) async {
      bool confirmed = false;
      await tester.pumpWidget(
        createWidget(
          title: 'Confirm Action',
          description: 'Do you want to proceed?',
          icon: Icons.help_outline,
          onConfirm: () {
            confirmed = true;
          },
        ),
      );

      await tester.tap(find.text('Log out'));
      await tester.pump();

      expect(confirmed, isTrue);
    });

    testWidgets('triggers onCancel callback when cancel button is pressed', (tester) async {
      bool cancelled = false;
      await tester.pumpWidget(
        createWidget(
          title: 'Confirm Action',
          description: 'Do you want to proceed?',
          icon: Icons.help_outline,
          onCancel: () {
            cancelled = true;
          },
        ),
      );

      await tester.tap(find.text('Cancel'));
      await tester.pump();

      expect(cancelled, isTrue);
    });
  });
}
