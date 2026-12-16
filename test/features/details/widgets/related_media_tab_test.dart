import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/details/cubit/related_media_cubit.dart';
import 'package:movixapp/features/details/data/media_details.dart';
import 'package:movixapp/features/details/data/media_season.dart';
import 'package:movixapp/features/details/data/related_media_data.dart';
import 'package:movixapp/features/details/data/related_media_repository.dart';
import 'package:movixapp/features/details/widgets/related_media_tab.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class FakeRelatedMediaRepository extends RelatedMediaRepository {
  FakeRelatedMediaRepository(this.results);

  final List<Result<RelatedMediaData>> results;
  int callCount = 0;
  Completer<Result<RelatedMediaData>>? pendingResult;

  @override
  Future<Result<RelatedMediaData>> getRelatedMedia({
    required MediaDetails details,
    CancelToken? cancelToken,
  }) {
    callCount++;

    if (pendingResult != null) {
      return pendingResult!.future;
    }

    final index = callCount - 1;
    return Future.value(
      results[index < results.length ? index : results.length - 1],
    );
  }
}

const _season = MediaSeason(
  id: 100,
  seasonNumber: 1,
  name: 'Season One',
  overview: 'Season overview.',
  airDate: '2024-01-01',
  episodeCount: 8,
);

const _tvDetails = MediaDetails(
  id: 10,
  type: 'tv',
  title: 'Test Show',
  overview: 'Show overview.',
  date: '2024-01-01',
  year: '2024',
  rating: '8.0',
  rawRating: 8,
  voteCount: 100,
  certification: '',
  language: 'English',
  genres: [],
  poster: null,
  backdrop: null,
  trailerKey: null,
  cast: [],
  status: 'Returning Series',
  seasons: [_season],
);

const _movieDetails = MediaDetails(
  id: 20,
  type: 'movie',
  title: 'Test Movie',
  overview: 'Movie overview.',
  date: '2024-01-01',
  year: '2024',
  rating: '7.0',
  rawRating: 7,
  voteCount: 100,
  certification: '',
  language: 'English',
  genres: [],
  poster: null,
  backdrop: null,
  trailerKey: null,
  cast: [],
  status: 'Released',
);

void main() {
  Widget createApp({required RelatedMediaCubit cubit, required bool isTv}) {
    return BlocProvider.value(
      value: cubit,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: RelatedMediaTab(isTv: isTv, tvId: _tvDetails.id),
          ),
        ),
      ),
    );
  }

  group('RelatedMediaTab', () {
    testWidgets('renders nothing before related media is loaded', (
      tester,
    ) async {
      final cubit = RelatedMediaCubit(
        repository: FakeRelatedMediaRepository([
          const Success(RelatedMediaData()),
        ]),
      );

      await tester.pumpWidget(createApp(cubit: cubit, isTv: false));

      expect(find.byType(SizedBox), findsOneWidget);
      expect(find.byType(GridView), findsNothing);

      await cubit.close();
    });

    testWidgets('renders loading placeholders', (tester) async {
      final repository = FakeRelatedMediaRepository([
        const Success(RelatedMediaData()),
      ]);
      repository.pendingResult = Completer<Result<RelatedMediaData>>();

      final cubit = RelatedMediaCubit(repository: repository);
      cubit.updateDetails(_movieDetails);

      final loadFuture = cubit.load();

      await tester.pumpWidget(createApp(cubit: cubit, isTv: false));

      expect(find.byType(GridView), findsOneWidget);
      expect(find.byType(ColoredBox), findsWidgets);

      repository.pendingResult!.complete(const Success(RelatedMediaData()));
      await loadFuture;
      await tester.pump();

      await cubit.close();
    });

    testWidgets('shows empty state for movies', (tester) async {
      final cubit = RelatedMediaCubit(
        repository: FakeRelatedMediaRepository([
          const Success(RelatedMediaData()),
        ]),
      );

      cubit.updateDetails(_movieDetails);
      await cubit.load();

      await tester.pumpWidget(createApp(cubit: cubit, isTv: false));

      final l10n = AppLocalizations.of(
        tester.element(find.byType(RelatedMediaTab)),
      )!;

      expect(find.text(l10n.noRelatedMovies), findsOneWidget);

      await cubit.close();
    });

    testWidgets('shows empty state for TV shows', (tester) async {
      final cubit = RelatedMediaCubit(
        repository: FakeRelatedMediaRepository([
          const Success(RelatedMediaData()),
        ]),
      );

      cubit.updateDetails(_tvDetails);
      await cubit.load();

      await tester.pumpWidget(createApp(cubit: cubit, isTv: true));

      final l10n = AppLocalizations.of(
        tester.element(find.byType(RelatedMediaTab)),
      )!;

      expect(find.text(l10n.noRelatedTvShows), findsOneWidget);

      await cubit.close();
    });

    testWidgets('renders TV seasons with their metadata', (tester) async {
      final cubit = RelatedMediaCubit(
        repository: FakeRelatedMediaRepository([
          const Success(RelatedMediaData(seasons: [_season])),
        ]),
      );

      cubit.updateDetails(_tvDetails);
      await cubit.load();

      await tester.pumpWidget(createApp(cubit: cubit, isTv: true));

      expect(find.byType(SeasonCard), findsOneWidget);
      expect(find.text('Season One'), findsOneWidget);
      expect(find.text('2024'), findsOneWidget);

      await cubit.close();
    });

    testWidgets('shows error and retries loading', (tester) async {
      final repository = FakeRelatedMediaRepository([
        const Failure(NetworkException(debugMessage: 'network error')),
        const Success(RelatedMediaData(seasons: [_season])),
      ]);

      final cubit = RelatedMediaCubit(repository: repository);
      cubit.updateDetails(_tvDetails);
      await cubit.load();

      await tester.pumpWidget(createApp(cubit: cubit, isTv: true));

      final l10n = AppLocalizations.of(
        tester.element(find.byType(RelatedMediaTab)),
      )!;

      expect(find.text(l10n.networkError), findsOneWidget);
      expect(find.text(l10n.retry), findsOneWidget);

      await tester.tap(find.text(l10n.retry));
      await tester.pumpAndSettle();

      expect(repository.callCount, 2);
      expect(find.byType(SeasonCard), findsOneWidget);

      await cubit.close();
    });
  });
}
