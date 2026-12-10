import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/features/calendar/cubit/add_reminder_cubit.dart';
import 'package:movixapp/features/calendar/widgets/reminder_search_section.dart';
import 'package:movixapp/features/search/data/search_api.dart';
import 'package:movixapp/l10n/app_localizations.dart';

import '../../../helpers/test_app.dart';

class MockSearchApi extends Mock implements SearchApi {}

void main() {
  testWidgets('shows movie search field by default', (tester) async {
    final cubit = AddReminderCubit(searchApi: MockSearchApi());

    await tester.pumpWidget(
      buildTestApp(
        child: BlocProvider.value(
          value: cubit,
          child: const ReminderSearchSection(),
        ),
      ),
    );

    final context = tester.element(find.byType(ReminderSearchSection));
    final l10n = AppLocalizations.of(context)!;

    expect(find.byType(TextField), findsOneWidget);
    expect(find.text(l10n.searchMovies), findsOneWidget);

    await cubit.close();
  });
}
