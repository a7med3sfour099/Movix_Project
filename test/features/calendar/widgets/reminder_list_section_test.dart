import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/features/calendar/cubit/calendar_cubit.dart';
import 'package:movixapp/features/calendar/data/reminder_item.dart';
import 'package:movixapp/features/calendar/widgets/reminder_card_widget.dart';
import 'package:movixapp/features/calendar/widgets/reminder_list_section.dart';

class MockCalendarCubit extends Mock implements CalendarCubit {}

void main() {
  testWidgets('shows empty message when no reminders exist', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReminderListSection(
            reminders: const [],
            cubit: MockCalendarCubit(),
          ),
        ),
      ),
    );

    expect(find.text('No reminders scheduled yet'), findsOneWidget);
  });

  testWidgets('groups reminders under their dates', (tester) async {
    final cubit = MockCalendarCubit();
    final first = DateTime.now().add(const Duration(days: 3));
    final later = first.add(const Duration(days: 1));
    final reminders = [
      _item('later', 'Later', later),
      _item('first', 'First', first),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ReminderListSection(reminders: reminders, cubit: cubit),
          ),
        ),
      ),
    );

    expect(find.text('First'), findsOneWidget);
    expect(find.text('Later'), findsOneWidget);
    expect(find.byType(ReminderCardWidget), findsNWidgets(2));
  });
}

ReminderItem _item(String id, String title, DateTime date) => ReminderItem(
  id: id,
  category: 'Movie',
  title: title,
  subtitle: 'Scheduled',
  time: '8:00 PM',
  posterUrl: '',
  date: date,
);
