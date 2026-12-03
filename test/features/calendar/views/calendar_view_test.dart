import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/features/calendar/cubit/calendar_cubit.dart';
import 'package:movixapp/features/calendar/cubit/calendar_state.dart';
import 'package:movixapp/features/calendar/views/calendar_view.dart';

class MockCalendarCubit extends Mock implements CalendarCubit {}

void main() {
  testWidgets('shows calendar, scheduled queue, and empty reminder state', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final cubit = MockCalendarCubit();
    final today = DateTime(2026, 12, 3);
    final state = CalendarState(
      selectedDate: today,
      currentMonth: DateTime(2026, 12),
    );
    when(() => cubit.state).thenReturn(state);
    when(() => cubit.stream).thenAnswer((_) => const Stream.empty());

    await tester.pumpWidget(MaterialApp(home: CalendarView(cubit: cubit)));

    expect(find.text('Calender'), findsOneWidget);
    expect(find.text('SCHEDULED QUEUE'), findsOneWidget);
    expect(find.text('0 Reminders Scheduled'), findsOneWidget);
    expect(find.text('No reminders scheduled yet'), findsOneWidget);
    expect(find.text('Add Reminder'), findsWidgets);
  });
}
