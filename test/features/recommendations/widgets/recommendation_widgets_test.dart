import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/recommendations/cubit/recommendation_cubit.dart';
import 'package:movixapp/features/recommendations/cubit/recommendation_state.dart';
import 'package:movixapp/features/recommendations/views/recommendations_view.dart';
import 'package:movixapp/features/recommendations/widgets/recommendation_grid_skeleton.dart';
import 'package:movixapp/features/recommendations/widgets/recommendation_section.dart';

class MockRecommendationCubit extends Mock implements RecommendationCubit {}

void main() {
  late MockRecommendationCubit cubit;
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

  setUp(() {
    cubit = MockRecommendationCubit();
    stateController = StreamController<RecommendationState>.broadcast();

    when(() => cubit.stream).thenAnswer((_) => stateController.stream);

    when(() => cubit.retry()).thenAnswer((_) async {});
  });

  tearDown(() async {
    await stateController.close();
  });

  Future<void> pumpSection(
    WidgetTester tester,
    RecommendationState state,
  ) async {
    when(() => cubit.state).thenReturn(state);

    await tester.pumpWidget(
      MaterialApp(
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
      MaterialApp(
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

      expect(find.text('Recommended For You'), findsNothing);
      expect(find.byType(RecommendationSection), findsOneWidget);
      expect(find.text('See More'), findsNothing);
    });

    testWidgets('hides section when recommendations are empty', (tester) async {
      await pumpSection(tester, const RecommendationState());

      expect(find.text('Recommended For You'), findsNothing);
      expect(find.text('See More'), findsNothing);
    });

    testWidgets('shows error message and retry button', (tester) async {
      await pumpSection(
        tester,
        const RecommendationState(error: 'Failed to load recommendations'),
      );

      expect(find.text('Failed to load recommendations'), findsOneWidget);

      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('calls cubit.retry when retry button is tapped', (
      tester,
    ) async {
      await pumpSection(
        tester,
        const RecommendationState(error: 'Something went wrong'),
      );

      await tester.tap(find.text('Try again'));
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

      expect(find.text('Recommended For You'), findsOneWidget);
      expect(find.text('See More'), findsOneWidget);
      expect(find.text('Fight Club'), findsOneWidget);
    });

    testWidgets('opens RecommendationsView when See More is tapped', (
      tester,
    ) async {
      await pumpSection(
        tester,
        RecommendationState(recommendations: recommendations),
      );

      await tester.tap(find.text('See More'));
      await tester.pumpAndSettle();

      expect(find.text('Recommendations'), findsOneWidget);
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

      expect(find.text('No recommendations available yet.'), findsOneWidget);
    });

    testWidgets('shows error message and retry button', (tester) async {
      await pumpRecommendationsView(
        tester,
        const RecommendationState(error: 'Failed to load recommendations'),
      );

      expect(find.text('Failed to load recommendations'), findsOneWidget);

      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('calls cubit.retry when retry button is tapped', (
      tester,
    ) async {
      await pumpRecommendationsView(
        tester,
        const RecommendationState(error: 'Something went wrong'),
      );

      await tester.tap(find.text('Try again'));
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
