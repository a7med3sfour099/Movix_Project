import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/features/calendar/cubit/add_reminder_cubit.dart';
import 'package:movixapp/features/calendar/widgets/reminder_search_section.dart';
import 'package:movixapp/features/search/data/search_api.dart';

class MockSearchApi extends Mock implements SearchApi {}

void main() {
  testWidgets('shows movie search field by default', (tester) async {
    final cubit = AddReminderCubit(searchApi: MockSearchApi());

    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: const MaterialApp(home: Scaffold(body: ReminderSearchSection())),
      ),
    );

    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Search movies...'), findsOneWidget);
    await cubit.close();
  });
}
