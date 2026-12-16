import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/core/bottom_bar_cubit.dart';
import 'package:movixapp/core/network/internet_cubit.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/home/widgets/home_tabs.dart';
import 'package:movixapp/features/library/cubit/library_cubit.dart';
import 'package:movixapp/features/library/cubit/library_state.dart';
import 'package:movixapp/features/library/data/library_filter.dart';
import 'package:movixapp/features/library/views/library_view.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class MockLibraryCubit extends Mock implements LibraryCubit {}

class MockInternetCubit extends Mock implements InternetCubit {}

void main() {
  late MockLibraryCubit libraryCubit;
  late MockInternetCubit internetCubit;

  final movie = MediaItem(
    id: 1,
    title: 'Test Movie',
    year: '2026',
    date: '2026-01-01',
    type: 'movie',
    rating: '8.0',
  );

  final show = MediaItem(
    id: 2,
    title: 'Test Show',
    year: '2025',
    date: '2025-01-01',
    type: 'tv',
    rating: '9.0',
  );

  Widget buildTestApp({
    LibraryState state = const LibraryState(),
    LibraryTab initialTab = LibraryTab.favorites,
  }) {
    libraryCubit = MockLibraryCubit();
    internetCubit = MockInternetCubit();

    when(() => libraryCubit.state).thenReturn(state);
    when(
      () => libraryCubit.stream,
    ).thenAnswer((_) => const Stream<LibraryState>.empty());
    when(() => libraryCubit.selectTab(any())).thenAnswer((_) {});
    when(() => libraryCubit.isWatched(any(), any())).thenReturn(false);
    when(() => libraryCubit.isInWatchlist(any(), any())).thenReturn(false);
    when(() => libraryCubit.isFavorite(any(), any())).thenReturn(false);

    when(() => internetCubit.state).thenReturn(const InternetState());
    when(
      () => internetCubit.stream,
    ).thenAnswer((_) => const Stream<InternetState>.empty());

    return MultiBlocProvider(
      providers: [
        BlocProvider<LibraryCubit>.value(value: libraryCubit),
        BlocProvider<InternetCubit>.value(value: internetCubit),
        BlocProvider<BottomBarCubit>(create: (_) => BottomBarCubit()),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: LibraryView(initialTab: initialTab),
      ),
    );
  }

  group('LibraryView interactions', () {
    testWidgets('shows empty watchlist state', (tester) async {
      await tester.pumpWidget(buildTestApp(initialTab: LibraryTab.watchlist));
      await tester.pumpAndSettle();

      final l10n = AppLocalizations.of(
        tester.element(find.byType(LibraryView)),
      )!;

      expect(find.text(l10n.yourWatchlistIsEmpty), findsOneWidget);
    });

    testWidgets('shows empty history state', (tester) async {
      await tester.pumpWidget(buildTestApp(initialTab: LibraryTab.history));
      await tester.pumpAndSettle();

      final l10n = AppLocalizations.of(
        tester.element(find.byType(LibraryView)),
      )!;

      expect(find.text(l10n.noHistoryYet), findsOneWidget);
    });

    testWidgets('switches to watchlist tab when tapped', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      final l10n = AppLocalizations.of(
        tester.element(find.byType(LibraryView)),
      )!;

      await tester.tap(find.text(l10n.watchlist));
      await tester.pumpAndSettle();

      expect(find.text(l10n.yourWatchlistIsEmpty), findsOneWidget);
      verify(
        () => libraryCubit.selectTab(LibraryTab.watchlist.index),
      ).called(1);
    });

    testWidgets('filters favorites to movies only', (tester) async {
      await tester.pumpWidget(
        buildTestApp(state: LibraryState(favorites: [movie, show])),
      );
      await tester.pumpAndSettle();

      final l10n = AppLocalizations.of(
        tester.element(find.byType(LibraryView)),
      )!;

      final moviesFilter = find.descendant(
        of: find.byType(HomeTabs),
        matching: find.text(l10n.movies),
      );

      await tester.tap(moviesFilter);
      await tester.pumpAndSettle();

      expect(find.text('Test Movie'), findsOneWidget);
      expect(find.text('Test Show'), findsNothing);
    });

    testWidgets('filters favorites to TV shows only', (tester) async {
      await tester.pumpWidget(
        buildTestApp(state: LibraryState(favorites: [movie, show])),
      );
      await tester.pumpAndSettle();

      final l10n = AppLocalizations.of(
        tester.element(find.byType(LibraryView)),
      )!;

      final tvFilter = find.descendant(
        of: find.byType(HomeTabs),
        matching: find.text(l10n.tvShows),
      );

      await tester.tap(tvFilter);
      await tester.pumpAndSettle();

      expect(find.text('Test Show'), findsOneWidget);
      expect(find.text('Test Movie'), findsNothing);
    });

    testWidgets('shows filter-specific empty message', (tester) async {
      await tester.pumpWidget(
        buildTestApp(state: LibraryState(favorites: [movie])),
      );
      await tester.pumpAndSettle();

      final l10n = AppLocalizations.of(
        tester.element(find.byType(LibraryView)),
      )!;

      final tvFilter = find.descendant(
        of: find.byType(HomeTabs),
        matching: find.text(l10n.tvShows),
      );

      await tester.tap(tvFilter);
      await tester.pumpAndSettle();

      expect(find.text(l10n.nothingForFilter(l10n.tvShows)), findsOneWidget);
    });
  });
}
