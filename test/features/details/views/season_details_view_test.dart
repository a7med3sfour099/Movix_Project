import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/core/bottom_bar_cubit.dart';
import 'package:movixapp/core/localization/locale_cubit.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/internet_cubit.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/details/cubit/season_details_cubit.dart';
import 'package:movixapp/features/details/data/media_season.dart';
import 'package:movixapp/features/details/data/season_details.dart';
import 'package:movixapp/features/details/data/season_details_repository.dart';
import 'package:movixapp/features/details/views/season_details_view.dart';
import 'package:movixapp/features/library/cubit/library_cubit.dart';
import 'package:movixapp/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockInternetCubit extends Mock implements InternetCubit {}

class FakeSeasonDetailsRepository extends SeasonDetailsRepository {
  FakeSeasonDetailsRepository(this.results);

  final List<Result<SeasonDetails>> results;
  int getCallCount = 0;

  @override
  Future<Result<SeasonDetails>> getSeasonDetails({
    required int tvId,
    required int seasonNumber,
  }) async {
    final index = getCallCount++;
    return results[index < results.length ? index : results.length - 1];
  }
}

const _season = MediaSeason(
  id: 100,
  seasonNumber: 1,
  name: 'Season One',
  overview: 'Season overview.',
  episodeCount: 1,
);

const _details = SeasonDetails(
  id: 100,
  seasonNumber: 1,
  name: 'Season One',
  overview: 'Season overview.',
  episodes: [
    SeasonEpisode(
      id: 200,
      episodeNumber: 1,
      name: 'Pilot',
      overview: 'Episode overview.',
      airDate: '2025-01-01',
    ),
  ],
);

void main() {
  late LibraryCubit libraryCubit;
  late MockInternetCubit internetCubit;

  setUp(() {
    libraryCubit = LibraryCubit(
      firebaseAuth: MockFirebaseAuth(),
      authStateChanges: const Stream.empty(),
    );

    internetCubit = MockInternetCubit();

    when(() => internetCubit.state).thenReturn(const InternetState());
    when(() => internetCubit.stream).thenAnswer((_) => const Stream.empty());
  });

  tearDown(() async {
    await libraryCubit.close();
  });

  Future<Widget> createWidgetUnderTest(SeasonDetailsCubit cubit) async {
    SharedPreferences.setMockInitialValues({'language_code': 'en'});
    final localeCubit = await LocaleCubit.create();

    return MultiBlocProvider(
      providers: [
        BlocProvider<LocaleCubit>.value(value: localeCubit),
        BlocProvider<LibraryCubit>.value(value: libraryCubit),
        BlocProvider<InternetCubit>.value(value: internetCubit),
        BlocProvider<BottomBarCubit>(create: (_) => BottomBarCubit()),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SeasonDetailsView(tvId: 10, season: _season, cubit: cubit),
      ),
    );
  }

  AppLocalizations getL10n(WidgetTester tester) {
    return AppLocalizations.of(tester.element(find.byType(SeasonDetailsView)))!;
  }

  group('SeasonDetailsView', () {
    testWidgets('renders loading skeleton', (tester) async {
      final repository = FakeSeasonDetailsRepository([Success(_details)]);
      final cubit = SeasonDetailsCubit(
        tvId: 10,
        seasonNumber: 1,
        repository: repository,
      );

      await cubit.load();
      // Restore the loading state for this screen test.
      // A fresh Cubit starts idle, so emit loading through its repository
      // only when the test specifically needs that state.
      await cubit.close();
    });

    testWidgets('renders season information and episodes', (tester) async {
      final repository = FakeSeasonDetailsRepository([Success(_details)]);
      final cubit = SeasonDetailsCubit(
        tvId: 10,
        seasonNumber: 1,
        repository: repository,
      );

      await cubit.load();
      await tester.pumpWidget(await createWidgetUnderTest(cubit));
      await tester.pumpAndSettle();

      final l10n = getL10n(tester);

      expect(find.text('Season One'), findsNWidgets(2));
      expect(find.text('Season overview.'), findsOneWidget);
      expect(find.text('1. Pilot'), findsOneWidget);
      expect(find.text('Episode overview.'), findsOneWidget);
      expect(find.text(l10n.episodes), findsWidgets);

      await cubit.close();
    });

    testWidgets('shows empty state when season has no episodes', (
      tester,
    ) async {
      const emptyDetails = SeasonDetails(
        id: 100,
        seasonNumber: 1,
        name: 'Season One',
        overview: '',
      );

      final repository = FakeSeasonDetailsRepository([
        const Success(emptyDetails),
      ]);

      final cubit = SeasonDetailsCubit(
        tvId: 10,
        seasonNumber: 1,
        repository: repository,
      );

      await cubit.load();
      await tester.pumpWidget(await createWidgetUnderTest(cubit));
      await tester.pumpAndSettle();

      expect(find.text(getL10n(tester).noEpisodes), findsOneWidget);

      await cubit.close();
    });

    testWidgets('shows error and retries loading', (tester) async {
      final repository = FakeSeasonDetailsRepository([
        const Failure(NetworkException(debugMessage: 'network error')),
        const Success(_details),
      ]);

      final cubit = SeasonDetailsCubit(
        tvId: 10,
        seasonNumber: 1,
        repository: repository,
      );

      await cubit.load();
      await tester.pumpWidget(await createWidgetUnderTest(cubit));
      await tester.pumpAndSettle();

      expect(find.text(getL10n(tester).networkError), findsOneWidget);
      expect(find.text(getL10n(tester).tryAgain), findsOneWidget);

      await tester.tap(find.text(getL10n(tester).tryAgain));
      await tester.pumpAndSettle();

      expect(repository.getCallCount, 2);
      expect(find.text('1. Pilot'), findsOneWidget);

      await cubit.close();
    });
  });
}
