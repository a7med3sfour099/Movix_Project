import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/features/calendar/cubit/add_reminder_cubit.dart';
import 'package:movixapp/features/calendar/cubit/calendar_cubit.dart';
import 'package:movixapp/features/calendar/data/reminder_item.dart';
import 'package:movixapp/features/calendar/views/add_reminder_view.dart';
import 'package:movixapp/l10n/app_localizations.dart';
import 'package:movixapp/features/search/data/search_api.dart';

import '../../../helpers/test_app.dart';

class MockCalendarCubit extends Mock implements CalendarCubit {}

class MockSearchApi extends Mock implements SearchApi {}

void main() {
  testWidgets('shows create form', (tester) async {
    final addCubit = AddReminderCubit(searchApi: MockSearchApi());

    await tester.pumpWidget(
      buildTestApp(
        child: AddReminderView(
          calendarCubit: MockCalendarCubit(),
          cubit: addCubit,
        ),
      ),
    );

    final context = tester.element(find.byType(AddReminderView));
    final l10n = AppLocalizations.of(context)!;

    expect(find.text(l10n.appReminder), findsOneWidget);
    expect(find.text(l10n.reminderType), findsOneWidget);
    expect(find.text(l10n.reminderTitle), findsOneWidget);
    expect(find.text(l10n.saveReminder), findsWidgets);

    await addCubit.close();
  });

  testWidgets('shows edit form for an existing reminder', (tester) async {
    final item = ReminderItem(
      id: 'existing',
      category: 'MOVIE PREMIERE',
      title: 'Saved Movie',
      subtitle: 'Scheduled premiere',
      time: '8:00 PM',
      posterUrl: '',
      date: DateTime(2026, 12, 5),
    );

    final addCubit = AddReminderCubit(
      initialItem: item,
      searchApi: MockSearchApi(),
    );

    await tester.pumpWidget(
      buildTestApp(
        child: AddReminderView(
          calendarCubit: MockCalendarCubit(),
          initialItem: item,
          cubit: addCubit,
        ),
      ),
    );

    final context = tester.element(find.byType(AddReminderView));
    final l10n = AppLocalizations.of(context)!;

    expect(find.text(l10n.editReminder), findsOneWidget);
    expect(find.text(l10n.saveChanges), findsWidgets);
    expect(find.text('Saved Movie'), findsOneWidget);

    await addCubit.close();
  });
}
