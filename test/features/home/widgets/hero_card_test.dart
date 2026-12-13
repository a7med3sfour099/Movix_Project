import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:movixapp/features/home/data/movie_details.dart';
import 'package:movixapp/features/home/widgets/hero_card.dart';
import 'package:movixapp/features/library/cubit/library_cubit.dart';
import 'package:movixapp/features/library/cubit/library_state.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class MockLibraryCubit extends Mock implements LibraryCubit {}

void main() {
  late MockLibraryCubit libraryCubit;

  final movie = Movie(
    id: 123,
    title: 'Interstellar',
    story: 'A team of explorers travels beyond this galaxy.',
    year: '2014',
    genre: 'Science Fiction',
    runtimeMinutes: 169,
    rating: '8.7',
  );

  Widget createWidget({Movie? testMovie}) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: BlocProvider<LibraryCubit>.value(
          value: libraryCubit,
          child: SingleChildScrollView(
            child: HeroCard(movie: testMovie ?? movie),
          ),
        ),
      ),
    );
  }

  setUp(() {
    libraryCubit = MockLibraryCubit();

    when(() => libraryCubit.state).thenReturn(const LibraryState());
    when(
      () => libraryCubit.stream,
    ).thenAnswer((_) => const Stream<LibraryState>.empty());

    when(() => libraryCubit.isInWatchlist(any(), any())).thenReturn(false);
  });

  group('HeroCard', () {
    testWidgets('displays movie title and story', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.text('Interstellar'), findsOneWidget);
      expect(
        find.text('A team of explorers travels beyond this galaxy.'),
        findsOneWidget,
      );
    });

    testWidgets('displays premiere year and movie duration', (tester) async {
      await tester.pumpWidget(createWidget());

      final context = tester.element(find.byType(HeroCard));
      final l10n = AppLocalizations.of(context)!;

      expect(
        find.text('${l10n.premiere} 2014 • 2${l10n.hours} 49${l10n.minutes}'),
        findsOneWidget,
      );
    });

    testWidgets('displays genre and rating badge', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.text('Science Fiction'), findsOneWidget);
      expect(find.text('8.7'), findsOneWidget);
    });

    testWidgets('hides genre label when genre is empty', (tester) async {
      final movieWithoutGenre = Movie(
        id: 123,
        title: 'Interstellar',
        story: 'Movie story',
        year: '2014',
        genre: '',
        runtimeMinutes: 169,
        rating: '8.7',
      );

      await tester.pumpWidget(createWidget(testMovie: movieWithoutGenre));

      expect(find.text('Science Fiction'), findsNothing);
    });

    testWidgets('limits story to three lines with ellipsis', (tester) async {
      await tester.pumpWidget(createWidget());

      final story = tester.widget<Text>(
        find.text('A team of explorers travels beyond this galaxy.'),
      );

      expect(story.maxLines, 3);
      expect(story.overflow, TextOverflow.ellipsis);
    });

    testWidgets('displays trailer and bookmark buttons', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.text('Watch Trailer'), findsOneWidget);
      expect(find.byType(InkWell), findsWidgets);
    });
  });
}
