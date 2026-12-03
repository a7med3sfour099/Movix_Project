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
          home: LibraryView(
            initialTab: LibraryTab.favorites,
            initialFilter: MediaFilter.all,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Library'), findsWidgets);
    expect(find.text('Favorites'), findsOneWidget);
    expect(find.text('Watchlist'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('No favorites yet'), findsOneWidget);
  });
}
