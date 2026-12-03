import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/features/calendar/cubit/add_reminder_cubit.dart';
import 'package:movixapp/features/calendar/cubit/calendar_cubit.dart';
import 'package:movixapp/features/calendar/data/reminder_item.dart';
import 'package:movixapp/features/calendar/views/add_reminder_view.dart';
import 'package:movixapp/features/search/data/search_api.dart';

class MockCalendarCubit extends Mock implements CalendarCubit {}

class MockSearchApi extends Mock implements SearchApi {}

void main() {
  testWidgets('shows create form', (tester) async {
    final addCubit = AddReminderCubit(searchApi: MockSearchApi());

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AddReminderView(
            calendarCubit: MockCalendarCubit(),
            cubit: addCubit,
          ),
        ),
      ),
    );

    expect(find.text('App Reminder'), findsOneWidget);
    expect(find.text('Reminder Type'), findsOneWidget);
    expect(find.text('Reminder Title'), findsOneWidget);
    expect(find.text('Save reminder'), findsWidgets);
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
      MaterialApp(
        home: Scaffold(
          body: AddReminderView(
            calendarCubit: MockCalendarCubit(),
            initialItem: item,
            cubit: addCubit,
          ),
        ),
      ),
    );

    expect(find.text('Edit Reminder'), findsOneWidget);
    expect(find.text('Save changes'), findsWidgets);
    expect(find.text('Saved Movie'), findsOneWidget);
    await addCubit.close();
  });
}
