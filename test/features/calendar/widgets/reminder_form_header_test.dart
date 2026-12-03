import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/calendar/widgets/reminder_form_header.dart';

void main() {
  testWidgets('shows create and edit header variants', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              ReminderFormHeader(isEditing: false),
              ReminderFormHeader(isEditing: true),
            ],
          ),
        ),
      ),
    );

    expect(find.text('App Reminder'), findsOneWidget);
    expect(find.text('Edit Reminder'), findsOneWidget);
    expect(
      find.text('Schedule alerts for upcoming premiers'),
      findsNWidgets(2),
    );
  });
}
