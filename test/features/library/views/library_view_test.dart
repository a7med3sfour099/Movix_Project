import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/core/bottom_bar_cubit.dart';
import 'package:movixapp/core/network/internet_cubit.dart';
import 'package:movixapp/features/library/cubit/library_cubit.dart';
import 'package:movixapp/features/library/cubit/library_state.dart';
import 'package:movixapp/features/library/data/library_filter.dart';
import 'package:movixapp/features/library/views/library_view.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class MockLibraryCubit extends Mock implements LibraryCubit {}

class MockInternetCubit extends Mock implements InternetCubit {}

void main() {
  testWidgets('LibraryView opens with title and empty favorites', (
    tester,
  ) async {
    final libraryCubit = MockLibraryCubit();
    const libraryState = LibraryState();
    when(() => libraryCubit.state).thenReturn(libraryState);
    when(() => libraryCubit.stream).thenAnswer((_) => const Stream.empty());

    final internetCubit = MockInternetCubit();
    const internetState = InternetState();
    when(() => internetCubit.state).thenReturn(internetState);
    when(() => internetCubit.stream).thenAnswer((_) => const Stream.empty());

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<LibraryCubit>.value(value: libraryCubit),
          BlocProvider<InternetCubit>.value(value: internetCubit),
          BlocProvider<BottomBarCubit>(create: (_) => BottomBarCubit()),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: LibraryView(
            initialTab: LibraryTab.favorites,
            initialFilter: MediaFilter.all,
          ),
        ),
      ),
    );
    await tester.pump();

    final l10n = AppLocalizations.of(tester.element(find.byType(LibraryView)))!;

    expect(find.text(l10n.library), findsWidgets);
    expect(find.text(l10n.favorites), findsOneWidget);
    expect(find.text(l10n.watchlist), findsOneWidget);
    expect(find.text(l10n.history), findsOneWidget);
    expect(find.text(l10n.noFavoritesYet), findsOneWidget);
  });
}
