import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/rating_calc.dart';
import 'package:movixapp/features/actors/screens/actor_profile_screen.dart';
import 'package:movixapp/features/details/views/media_details_view.dart';
import 'package:movixapp/features/search/data/search_result.dart';
import 'package:movixapp/features/search/widgets/search_result_tile.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class _TestNavigatorObserver extends NavigatorObserver {
  Route<dynamic>? pushedRoute;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushedRoute = route;
  }
}

void main() {
  Widget wrap(Widget child, {NavigatorObserver? observer}) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      navigatorObservers: observer == null ? [] : [observer],
      home: Scaffold(body: child),
    );
  }

  group('SearchResultTile', () {
    testWidgets('renders movie badge, title, year, and rating', (tester) async {
      const movie = SearchResult(
        id: 1,
        type: 'movie',
        title: 'Inception',
        date: '2010-07-16',
        year: 2010,
        rating: 8.8,
        genreIds: [],
      );

      await tester.pumpWidget(wrap(const SearchResultTile(result: movie)));

      expect(find.text('Movie'), findsOneWidget);
      expect(find.text('Inception'), findsOneWidget);
      expect(find.text('2010'), findsOneWidget);
      expect(find.text(toFiveScale(8.8).toStringAsFixed(1)), findsOneWidget);
    });

    testWidgets(
      'renders TV Show badge and hides missing year, rating, and subtitle',
      (tester) async {
        const tvShow = SearchResult(
          id: 2,
          type: 'tv',
          title: 'Dark',
          date: '',
          year: null,
          rating: 0,
          genreIds: [],
        );

        await tester.pumpWidget(wrap(const SearchResultTile(result: tvShow)));

        expect(find.text('TV Show'), findsOneWidget);
        expect(find.text('Dark'), findsOneWidget);
        expect(find.textContaining('\u2022'), findsNothing);
        expect(find.text('0.0'), findsNothing);
      },
    );

    testWidgets(
      'renders Actor badge, knownFor top 3, and department for male person',
      (tester) async {
        const actor = SearchResult(
          id: 3,
          type: 'person',
          title: 'Leonardo DiCaprio',
          date: '',
          rating: 0,
          genreIds: [],
          department: 'Acting',
          gender: 2,
          knownFor: ['Inception', 'Titanic', 'The Revenant', 'Shutter Island'],
        );

        await tester.pumpWidget(wrap(const SearchResultTile(result: actor)));

        expect(find.text('Actor'), findsOneWidget);
        expect(find.text('Leonardo DiCaprio'), findsOneWidget);
        expect(find.text('Inception, Titanic, The Revenant'), findsOneWidget);
        expect(find.text('Acting'), findsOneWidget);
      },
    );

    testWidgets('renders Actress badge when gender is 1', (tester) async {
      const actress = SearchResult(
        id: 4,
        type: 'person',
        title: 'Emma Stone',
        date: '',
        rating: 0,
        genreIds: [],
        department: 'Acting',
        gender: 1,
      );

      await tester.pumpWidget(wrap(const SearchResultTile(result: actress)));

      expect(find.text('Actress'), findsOneWidget);
    });

    testWidgets('calls onOpen and navigates to MediaDetailsView on media tap', (
      tester,
    ) async {
      var opened = false;
      final observer = _TestNavigatorObserver();

      const movie = SearchResult(
        id: 10,
        type: 'movie',
        title: 'Interstellar',
        date: '2014-11-07',
        year: 2014,
        rating: 8.6,
        genreIds: [],
      );

      await tester.pumpWidget(
        wrap(
          SearchResultTile(result: movie, onOpen: () => opened = true),
          observer: observer,
        ),
      );

      await tester.tap(find.byType(SearchResultTile));

      expect(opened, isTrue);
      final route = observer.pushedRoute as MaterialPageRoute;
      final destination = route.builder(
        tester.element(find.byType(SearchResultTile)),
      );
      expect(destination, isA<MediaDetailsView>());
    });

    testWidgets('navigates to ActorProfileScreen on person tap', (
      tester,
    ) async {
      final observer = _TestNavigatorObserver();

      const actor = SearchResult(
        id: 20,
        type: 'person',
        title: 'Cillian Murphy',
        date: '',
        rating: 0,
        genreIds: [],
        department: 'Acting',
        gender: 2,
      );

      await tester.pumpWidget(
        wrap(const SearchResultTile(result: actor), observer: observer),
      );

      await tester.tap(find.byType(SearchResultTile));

      final route = observer.pushedRoute as MaterialPageRoute;
      final destination = route.builder(
        tester.element(find.byType(SearchResultTile)),
      );
      expect(destination, isA<ActorProfileScreen>());
    });
  });
}
