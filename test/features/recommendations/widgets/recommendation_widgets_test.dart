import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:movixapp/core/bottom_bar_cubit.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/internet_cubit.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/recommendations/cubit/recommendation_cubit.dart';
import 'package:movixapp/features/recommendations/cubit/recommendation_state.dart';
import 'package:movixapp/features/recommendations/views/recommendations_view.dart';
import 'package:movixapp/features/recommendations/widgets/recommendation_grid_skeleton.dart';
import 'package:movixapp/features/recommendations/widgets/recommendation_section.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class MockRecommendationCubit extends Mock implements RecommendationCubit {}

class MockInternetCubit extends Mock implements InternetCubit {}

void main() {
  late MockRecommendationCubit cubit;
  late MockInternetCubit internetCubit;
  late BottomBarCubit bottomBarCubit;
  late StreamController<RecommendationState> stateController;

  final testMovie = MediaItem(
    id: 550,
    title: 'Fight Club',
    year: '1999',
    date: '1999-10-15',
    type: 'movie',
    rating: '8.4',
    genreId: 18,
  );

  final recommendations = [testMovie];

  final testException = NetworkException(debugMessage: 'Test network error');

  setUp(() {
    cubit = MockRecommendationCubit();
    internetCubit = MockInternetCubit();
    bottomBarCubit = BottomBarCubit();
    stateController = StreamController<RecommendationState>.broadcast();

    when(() => cubit.stream).thenAnswer((_) => stateController.stream);
    when(() => cubit.retry()).thenAnswer((_) async {});

    when(() => internetCubit.state).thenReturn(const InternetState());
    when(
      () => internetCubit.stream,
    ).thenAnswer((_) => const Stream<InternetState>.empty());
  });

  tearDown(() async {
    await stateController.close();
    await bottomBarCubit.close();
  });

  Future<AppLocalizations> getL10n() {
    return AppLocalizations.delegate.load(const Locale('en'));
  }

  Widget buildTestApp({required Widget home}) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<InternetCubit>.value(value: internetCubit),
        BlocProvider<BottomBarCubit>.value(value: bottomBarCubit),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    );
  }

  Future<void> pumpSection(
    WidgetTester tester,
    RecommendationState state,
  ) async {
    when(() => cubit.state).thenReturn(state);

    await tester.pumpWidget(
      buildTestApp(
        home: Scaffold(
          body: BlocProvider<RecommendationCubit>.value(
            value: cubit,
            child: const RecommendationSection(),
          ),
        ),
      ),
    );
  }

  Future<void> pumpRecommendationsView(
    WidgetTester tester,
    RecommendationState state,
  ) async {
    when(() => cubit.state).thenReturn(state);

    await tester.pumpWidget(
      buildTestApp(
        home: BlocProvider<RecommendationCubit>.value(
          value: cubit,
          child: const Recommendationsview(),
        ),
      ),
    );
  }

  group('RecommendationSection Widget Tests', () {
    testWidgets('shows SectionSkeleton while loading', (tester) async {
      await pumpSection(tester, const RecommendationState(loading: true));

      expect(find.byType(RecommendationSection), findsOneWidget);
      expect(find.text('Recommended For You'), findsNothing);
      expect(find.text('See More'), findsNothing);
    });

    testWidgets('hides section when recommendations are empty', (tester) async {
      await pumpSection(tester, const RecommendationState());

      expect(find.text('Recommended For You'), findsNothing);
      expect(find.text('See More'), findsNothing);
    });

    testWidgets('shows error message and retry button', (tester) async {
      await pumpSection(tester, RecommendationState(error: testException));

      final l10n = await getL10n();

      expect(find.text(l10n.networkError), findsOneWidget);
      expect(find.text(l10n.tryAgain), findsOneWidget);
    });

    testWidgets('calls cubit.retry when retry button is tapped', (
      tester,
    ) async {
      await pumpSection(tester, RecommendationState(error: testException));

      final l10n = await getL10n();

      await tester.tap(find.text(l10n.tryAgain));
      await tester.pump();

      verify(() => cubit.retry()).called(1);
    });

    testWidgets('shows recommendation section when data is available', (
      tester,
    ) async {
      await pumpSection(
        tester,
        RecommendationState(recommendations: recommendations),
      );

      final l10n = await getL10n();

      expect(find.text(l10n.recommendedForYou), findsOneWidget);
      expect(find.text(l10n.seeMore), findsOneWidget);
      expect(find.text('Fight Club'), findsOneWidget);
    });

    testWidgets('opens RecommendationsView when See More is tapped', (
      tester,
    ) async {
      await pumpSection(
        tester,
        RecommendationState(recommendations: recommendations),
      );

      final l10n = await getL10n();

      await tester.tap(find.text(l10n.seeMore));
      await tester.pumpAndSettle();

      final viewL10n = await getL10n();

      expect(find.text(viewL10n.recommendations), findsOneWidget);
    });
  });

  group('RecommendationsView Widget Tests', () {
    testWidgets('shows grid skeleton while loading', (tester) async {
      await pumpRecommendationsView(
        tester,
        const RecommendationState(loading: true),
      );

      expect(find.byType(RecommendationGridSkeleton), findsOneWidget);
    });

    testWidgets('shows empty message when recommendations are empty', (
      tester,
    ) async {
      await pumpRecommendationsView(tester, const RecommendationState());

      final l10n = await getL10n();

      expect(find.text(l10n.noRecommendationsAvailableYet), findsOneWidget);
    });

    testWidgets('shows error message and retry button', (tester) async {
      await pumpRecommendationsView(
        tester,
        RecommendationState(error: testException),
      );

      final l10n = await getL10n();

      expect(find.text(l10n.networkError), findsOneWidget);
      expect(find.text(l10n.tryAgain), findsOneWidget);
    });

    testWidgets('calls cubit.retry when retry button is tapped', (
      tester,
    ) async {
      await pumpRecommendationsView(
        tester,
        RecommendationState(error: testException),
      );

      final l10n = await getL10n();

      await tester.tap(find.text(l10n.tryAgain));
      await tester.pump();

      verify(() => cubit.retry()).called(1);
    });

    testWidgets('displays recommendations in the grid', (tester) async {
      await pumpRecommendationsView(
        tester,
        RecommendationState(recommendations: recommendations),
      );

      expect(find.text('Fight Club'), findsOneWidget);
    });
  });
}
