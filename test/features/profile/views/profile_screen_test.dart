import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:movixapp/core/bottom_bar_cubit.dart';
import 'package:movixapp/core/network/internet_cubit.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/library/cubit/library_cubit.dart';
import 'package:movixapp/features/library/cubit/library_state.dart';
import 'package:movixapp/features/profile/cubit/profile_cubit.dart';
import 'package:movixapp/features/profile/views/profile_screen.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class MockLibraryCubit extends Mock implements LibraryCubit {}

class MockProfileCubit extends Mock implements ProfileCubit {}

class MockBottomBarCubit extends Mock implements BottomBarCubit {}

class MockInternetCubit extends Mock implements InternetCubit {}

void main() {
  late MockLibraryCubit libraryCubit;
  late MockProfileCubit profileCubit;
  late MockBottomBarCubit bottomBarCubit;
  late MockInternetCubit internetCubit;

  setUp(() {
    libraryCubit = MockLibraryCubit();
    profileCubit = MockProfileCubit();
    bottomBarCubit = MockBottomBarCubit();
    internetCubit = MockInternetCubit();

    when(
      () => libraryCubit.stream,
    ).thenAnswer((_) => const Stream<LibraryState>.empty());
    when(
      () => profileCubit.stream,
    ).thenAnswer((_) => const Stream<String>.empty());
    when(
      () => bottomBarCubit.stream,
    ).thenAnswer((_) => const Stream<int>.empty());
    when(
      () => internetCubit.stream,
    ).thenAnswer((_) => const Stream<InternetState>.empty());

    when(() => profileCubit.state).thenReturn('');
    when(() => bottomBarCubit.state).thenReturn(0);
    when(() => bottomBarCubit.previousIndex).thenReturn(0);
    when(() => internetCubit.state).thenReturn(const InternetState());
  });

  MediaItem createMedia(int id, String title, String type) {
    return MediaItem(
      id: id,
      title: title,
      year: '2026',
      date: '2026-01-01',
      type: type,
      rating: '8.0',
    );
  }

  Future<void> pumpProfileScreen(
    WidgetTester tester,
    LibraryState state,
  ) async {
    when(() => libraryCubit.state).thenReturn(state);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<LibraryCubit>.value(value: libraryCubit),
          BlocProvider<ProfileCubit>.value(value: profileCubit),
          BlocProvider<BottomBarCubit>.value(value: bottomBarCubit),
          BlocProvider<InternetCubit>.value(value: internetCubit),
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ProfileScreen(displayName: 'Test User'),
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  group('ProfileScreen', () {
    testWidgets('displays user name and library statistics', (tester) async {
      final state = LibraryState(
        favorites: [
          createMedia(1, 'Favorite Movie', 'movie'),
          createMedia(2, 'Favorite Show', 'tv'),
        ],
        watchlist: [
          createMedia(3, 'Watch Movie 1', 'movie'),
          createMedia(4, 'Watch Movie 2', 'movie'),
          createMedia(5, 'Watch Show', 'tv'),
        ],
        history: [
          createMedia(6, 'Watched Movie', 'movie'),
          createMedia(7, 'Watched Show', 'tv'),
        ],
      );

      await pumpProfileScreen(tester, state);

      final context = tester.element(find.byType(ProfileScreen));
      final l10n = AppLocalizations.of(context)!;

      expect(find.text('Test User'), findsOneWidget);

      expect(find.text(l10n.watchedHistory), findsOneWidget);
      expect(find.text(l10n.watchlist), findsOneWidget);
      expect(find.text(l10n.allTimeFavorites), findsOneWidget);

      // Watched: 1 movie, 1 TV show.
      // Watchlist: 2 movies, 1 TV show.
      // Favorites: 1 movie, 1 TV show.
      expect(find.text('1'), findsNWidgets(5));
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('displays zero counts when library is empty', (tester) async {
      await pumpProfileScreen(tester, const LibraryState());

      expect(find.text('Test User'), findsOneWidget);
      expect(find.text('0'), findsNWidgets(6));
    });
  });
}
