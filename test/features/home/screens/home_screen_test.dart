import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/home/cubit/home_tab_cubit.dart';
import 'package:movixapp/features/home/screens/home_screen.dart';
import 'package:movixapp/features/home/widgets/home_header.dart';
import 'package:movixapp/features/home/widgets/home_tabs.dart';
import 'package:movixapp/features/home/widgets/search_bar_field.dart';

import 'package:movixapp/features/profile/cubit/profile_cubit.dart';
import 'package:movixapp/features/library/cubit/library_cubit.dart';
import 'package:movixapp/features/library/cubit/library_state.dart';
import 'package:movixapp/features/recommendations/cubit/recommendation_cubit.dart';
import 'package:movixapp/features/recommendations/cubit/recommendation_state.dart';

import 'package:movixapp/l10n/app_localizations.dart';

class MockProfileCubit extends Mock implements ProfileCubit {}

class MockLibraryCubit extends Mock implements LibraryCubit {}

class MockRecommendationCubit extends Mock implements RecommendationCubit {}

void main() {
  late MockProfileCubit profileCubit;
  late MockLibraryCubit libraryCubit;
  late MockRecommendationCubit recommendationCubit;
  late HomeTabCubit homeTabCubit;

  setUp(() {
    profileCubit = MockProfileCubit();
    libraryCubit = MockLibraryCubit();
    recommendationCubit = MockRecommendationCubit();
    homeTabCubit = HomeTabCubit();

    when(() => profileCubit.state).thenReturn('');
    when(
      () => profileCubit.stream,
    ).thenAnswer((_) => const Stream<String>.empty());

    when(() => libraryCubit.state).thenReturn(const LibraryState());
    when(
      () => libraryCubit.stream,
    ).thenAnswer((_) => const Stream<LibraryState>.empty());

    when(
      () => recommendationCubit.state,
    ).thenReturn(const RecommendationState());
    when(
      () => recommendationCubit.stream,
    ).thenAnswer((_) => const Stream<RecommendationState>.empty());
  });

  tearDown(() async {
    await homeTabCubit.close();
  });

  Widget createTestWidget() {
    return MultiBlocProvider(
      providers: [
        BlocProvider<HomeTabCubit>.value(value: homeTabCubit),
        BlocProvider<ProfileCubit>.value(value: profileCubit),
        BlocProvider<LibraryCubit>.value(value: libraryCubit),
        BlocProvider<RecommendationCubit>.value(value: recommendationCubit),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: HomeScreen(
          countFetcher: (_, {query}) async => const Success(0),
          bottomNavigationBar: const SizedBox.shrink(),
          contentBuilder: (context, tab, l10n) {
            return Text('home-content-$tab');
          },
        ),
      ),
    );
  }

  group('HomeScreen', () {
    testWidgets('displays home header, search bar and tabs', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.byType(HomeHeader), findsOneWidget);
      expect(find.byType(CustomSearchBar), findsOneWidget);
      expect(find.byType(HomeTabs), findsOneWidget);
    });

    testWidgets('displays all four home tabs', (tester) async {
      await tester.pumpWidget(createTestWidget());

      final context = tester.element(find.byType(HomeScreen));
      final l10n = AppLocalizations.of(context)!;

      expect(find.text(l10n.all), findsOneWidget);
      expect(find.text(l10n.movies), findsOneWidget);
      expect(find.text(l10n.tvShows), findsOneWidget);
      expect(find.text(l10n.actors), findsOneWidget);
    });

    testWidgets('starts with All tab selected', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(homeTabCubit.state, 0);
      expect(find.text('home-content-0'), findsOneWidget);
    });

    testWidgets('changes content when Movies tab is selected', (tester) async {
      await tester.pumpWidget(createTestWidget());

      final context = tester.element(find.byType(HomeScreen));
      final l10n = AppLocalizations.of(context)!;

      await tester.tap(find.text(l10n.movies));
      await tester.pumpAndSettle();

      expect(homeTabCubit.state, 1);
      expect(find.text('home-content-1'), findsOneWidget);
      expect(find.text('home-content-0'), findsNothing);
    });

    testWidgets('changes content when TV Shows tab is selected', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget());

      final context = tester.element(find.byType(HomeScreen));
      final l10n = AppLocalizations.of(context)!;

      await tester.tap(find.text(l10n.tvShows));
      await tester.pumpAndSettle();

      expect(homeTabCubit.state, 2);
      expect(find.text('home-content-2'), findsOneWidget);
    });

    testWidgets('changes content when Actors tab is selected', (tester) async {
      await tester.pumpWidget(createTestWidget());

      final context = tester.element(find.byType(HomeScreen));
      final l10n = AppLocalizations.of(context)!;

      await tester.tap(find.text(l10n.actors));
      await tester.pumpAndSettle();

      expect(homeTabCubit.state, 3);
      expect(find.text('home-content-3'), findsOneWidget);
    });

    testWidgets('updates search hint according to selected tab', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget());

      final context = tester.element(find.byType(HomeScreen));
      final l10n = AppLocalizations.of(context)!;

      expect(find.text(l10n.searchAllHint), findsOneWidget);

      await tester.tap(find.text(l10n.movies));
      await tester.pumpAndSettle();

      expect(find.text(l10n.searchMoviesHint), findsOneWidget);

      await tester.tap(find.text(l10n.tvShows));
      await tester.pumpAndSettle();

      expect(find.text(l10n.searchTvShowsHint), findsOneWidget);

      await tester.tap(find.text(l10n.actors));
      await tester.pumpAndSettle();

      expect(find.text(l10n.searchActorsHint), findsOneWidget);
    });
  });
}
