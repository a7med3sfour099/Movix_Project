import 'dart:async';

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
import 'package:movixapp/features/details/cubit/episode_details_cubit.dart';
import 'package:movixapp/features/details/data/episode_details.dart';
import 'package:movixapp/features/details/data/episode_details_repository.dart';
import 'package:movixapp/features/details/data/season_details.dart';
import 'package:movixapp/features/details/views/episode_details_view.dart';
import 'package:movixapp/features/details/widgets/episode_details_skeleton.dart';
import 'package:movixapp/features/library/cubit/library_cubit.dart';
import 'package:movixapp/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockInternetCubit extends Mock implements InternetCubit {}

class FakeEpisodeDetailsRepository extends EpisodeDetailsRepository {
  FakeEpisodeDetailsRepository(this.results);

  final List<Result<EpisodeDetails>> results;
  int getCallCount = 0;
  Completer<Result<EpisodeDetails>>? pendingResult;

  @override
  Future<Result<EpisodeDetails>> getEpisodeDetails({
    required int tvId,
    required int seasonNumber,
    required int episodeNumber,
  }) {
    getCallCount++;

    if (pendingResult != null) {
      return pendingResult!.future;
    }

    final index = getCallCount - 1;
    return Future.value(
      results[index < results.length ? index : results.length - 1],
    );
  }
}

const _episode = SeasonEpisode(
  id: 200,
  episodeNumber: 1,
  name: 'Pilot',
  overview: 'Episode overview.',
  airDate: '2025-01-01',
);

const _details = EpisodeDetails(
  id: 200,
  name: 'Pilot Episode',
  overview: 'Full episode overview.',
  airDate: '2025-01-01',
  runtime: 45,
  rating: 8.5,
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

  Future<Widget> createWidgetUnderTest(EpisodeDetailsCubit cubit) async {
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
        home: EpisodeDetailsView(
          episode: _episode,
          seasonNumber: 1,
          tvId: 10,
          cubit: cubit,
        ),
      ),
    );
  }

  AppLocalizations getL10n(WidgetTester tester) {
    return AppLocalizations.of(
      tester.element(find.byType(EpisodeDetailsView)),
    )!;
  }

  group('EpisodeDetailsView', () {
    testWidgets('renders loading skeleton while details are loading', (
      tester,
    ) async {
      final repository = FakeEpisodeDetailsRepository([Success(_details)]);
      repository.pendingResult = Completer<Result<EpisodeDetails>>();

      final cubit = EpisodeDetailsCubit(
        tvId: 10,
        seasonNumber: 1,
        episodeNumber: 1,
        repository: repository,
      );

      final loadFuture = cubit.load();

      await tester.pumpWidget(await createWidgetUnderTest(cubit));

      expect(find.byType(EpisodeDetailsSkeleton), findsOneWidget);

      repository.pendingResult!.complete(const Success(_details));
      await loadFuture;
      await tester.pumpAndSettle();

      expect(find.text('Full episode overview.'), findsOneWidget);

      await cubit.close();
    });

    testWidgets('renders episode details and metadata', (tester) async {
      final repository = FakeEpisodeDetailsRepository([Success(_details)]);

      final cubit = EpisodeDetailsCubit(
        tvId: 10,
        seasonNumber: 1,
        episodeNumber: 1,
        repository: repository,
      );

      await cubit.load();

      await tester.pumpWidget(await createWidgetUnderTest(cubit));
      await tester.pumpAndSettle();

      final l10n = getL10n(tester);

      expect(find.text('Pilot Episode'), findsWidgets);
      expect(find.text('Full episode overview.'), findsOneWidget);
      expect(find.text('${l10n.season} 1'), findsOneWidget);
      expect(find.text('${l10n.episode} 1'), findsOneWidget);
      expect(find.text('45 ${l10n.minutes}'), findsOneWidget);
      expect(find.text('8.5'), findsOneWidget);
      expect(find.text('2025-01-01'), findsOneWidget);

      await cubit.close();
    });

    testWidgets('shows fallback when overview is empty', (tester) async {
      const emptyOverview = EpisodeDetails(
        id: 200,
        name: 'Pilot Episode',
        overview: '',
      );

      final repository = FakeEpisodeDetailsRepository([
        const Success(emptyOverview),
      ]);

      final cubit = EpisodeDetailsCubit(
        tvId: 10,
        seasonNumber: 1,
        episodeNumber: 1,
        repository: repository,
      );

      await cubit.load();

      await tester.pumpWidget(await createWidgetUnderTest(cubit));
      await tester.pumpAndSettle();

      expect(find.text(getL10n(tester).noOverviewAvailable), findsOneWidget);

      await cubit.close();
    });

    testWidgets('shows error and retries loading', (tester) async {
      final repository = FakeEpisodeDetailsRepository([
        const Failure(NetworkException(debugMessage: 'network error')),
        const Success(_details),
      ]);

      final cubit = EpisodeDetailsCubit(
        tvId: 10,
        seasonNumber: 1,
        episodeNumber: 1,
        repository: repository,
      );

      await cubit.load();

      await tester.pumpWidget(await createWidgetUnderTest(cubit));
      await tester.pumpAndSettle();

      final l10n = getL10n(tester);

      expect(find.text(l10n.networkError), findsOneWidget);
      expect(find.text(l10n.tryAgain), findsOneWidget);

      await tester.tap(find.text(l10n.tryAgain));
      await tester.pumpAndSettle();

      expect(repository.getCallCount, 2);
      expect(find.text('Full episode overview.'), findsOneWidget);

      await cubit.close();
    });
  });
}
