import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/calendar/widgets/reminder_form_header.dart';
import 'package:movixapp/l10n/app_localizations.dart';

import '../../../helpers/test_app.dart';

void main() {
  testWidgets('shows create and edit header variants', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        child: const SingleChildScrollView(
          child: Column(
            children: [
              ReminderFormHeader(isEditing: false),
              ReminderFormHeader(isEditing: true),
            ],
          ),
        ),
      ),
    );

    final context = tester.element(find.byType(ReminderFormHeader).first);
    final l10n = AppLocalizations.of(context)!;

    expect(find.text(l10n.appReminder), findsOneWidget);
    expect(find.text(l10n.editReminder), findsOneWidget);
    expect(find.text(l10n.scheduleAlertsDescription), findsNWidgets(2));
  });
}
