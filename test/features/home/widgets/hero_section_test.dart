import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/core/localization/locale_cubit.dart';

import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/home/cubit/hero_cubit.dart';
import 'package:movixapp/features/home/data/movie_details.dart';
import 'package:movixapp/features/home/widgets/hero_card.dart';
import 'package:movixapp/features/home/widgets/hero_section.dart';
import 'package:movixapp/features/home/widgets/hero_skeleton.dart';
import 'package:movixapp/features/library/cubit/library_cubit.dart';
import 'package:movixapp/features/library/cubit/library_state.dart';
import 'package:movixapp/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockLibraryCubit extends Mock implements LibraryCubit {}

late LocaleCubit localeCubit;

void main() {
  late MockLibraryCubit libraryCubit;

  final movie = Movie(
    id: 1,
    title: 'The Odyssey',
    story: 'Test movie story',
    year: '2026',
    genre: 'Adventure',
    runtimeMinutes: 150,
    rating: '8.5',
  );

  Widget createWidget(HeroCubit cubit) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider<LocaleCubit>.value(
        value: localeCubit,
        child: BlocProvider<LibraryCubit>.value(
          value: libraryCubit,
          child: Scaffold(
            body: SingleChildScrollView(child: HeroSection(cubit: cubit)),
          ),
        ),
      ),
    );
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({'language_code': 'en'});
    localeCubit = await LocaleCubit.create();
    libraryCubit = MockLibraryCubit();

    when(() => libraryCubit.state).thenReturn(const LibraryState());

    when(
      () => libraryCubit.stream,
    ).thenAnswer((_) => const Stream<LibraryState>.empty());

    when(() => libraryCubit.isInWatchlist(any(), any())).thenReturn(false);
  });

  tearDown(() async {
    await localeCubit.close();
  });

  group('HeroSection', () {
    testWidgets('displays HeroSkeleton while loading', (tester) async {
      final completer = Completer<Result<Movie>>();

      final cubit = HeroCubit(findMovie: (_, _) => completer.future);

      await tester.pumpWidget(createWidget(cubit));

      final loadingFuture = cubit.loadMovie();
      await tester.pump();

      expect(find.byType(HeroSkeleton), findsOneWidget);

      completer.complete(Success(movie));
      await loadingFuture;

      await cubit.close();
    });

    testWidgets('displays HeroCard when movie is loaded', (tester) async {
      final cubit = HeroCubit(findMovie: (_, _) async => Success(movie));

      await cubit.loadMovie();

      await tester.pumpWidget(createWidget(cubit));

      expect(find.byType(HeroCard), findsOneWidget);
      expect(find.text('The Odyssey'), findsOneWidget);

      await cubit.close();
    });

    testWidgets('displays error message when loading fails', (tester) async {
      final cubit = HeroCubit(
        findMovie: (_, _) async => const Failure(NetworkException()),
      );

      await cubit.loadMovie();

      await tester.pumpWidget(createWidget(cubit));

      final context = tester.element(find.byType(HeroSection));
      final l10n = AppLocalizations.of(context)!;

      expect(find.text(l10n.networkError), findsOneWidget);
      expect(find.text(l10n.tryAgain), findsOneWidget);
      expect(find.byType(HeroCard), findsNothing);

      await cubit.close();
    });

    testWidgets('retries loading movie when Try again is tapped', (
      tester,
    ) async {
      var attempts = 0;

      final cubit = HeroCubit(
        findMovie: (_, _) async {
          attempts++;

          if (attempts == 1) {
            return const Failure(NetworkException());
          }

          return Success(movie);
        },
      );

      await cubit.loadMovie();

      await tester.pumpWidget(createWidget(cubit));

      expect(find.text('Try again'), findsOneWidget);
      expect(attempts, 1);

      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();

      expect(attempts, 2);
      expect(find.byType(HeroCard), findsOneWidget);
      expect(find.text('The Odyssey'), findsOneWidget);

      await cubit.close();
    });
  });
}
