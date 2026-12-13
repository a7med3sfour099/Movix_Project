import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/services/genres_service.dart';
import 'package:movixapp/features/search/data/search_filters.dart';
import 'package:movixapp/features/search/data/search_result.dart';
import 'package:flutter/material.dart';
import 'package:movixapp/l10n/app_localizations.dart';

void main() {
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });
  group('SearchSortText', () {
    test('label returns the correct text for each sort option', () {
      expect(SearchSort.popularity.label(l10n), 'Popularity');
      expect(SearchSort.rating.label(l10n), 'Rating');
      expect(SearchSort.releaseDate.label(l10n), 'Release Date');
      expect(SearchSort.title.label(l10n), 'Title');
    });

    test('hint returns the correct text based on sort direction', () {
      expect(SearchSort.popularity.hint(l10n, true), 'Least popular first');
      expect(SearchSort.popularity.hint(l10n, false), 'Most popular first');

      expect(SearchSort.rating.hint(l10n, true), '0 → 10');
      expect(SearchSort.rating.hint(l10n, false), '10 → 0');

      expect(SearchSort.releaseDate.hint(l10n, true), 'Oldest first');
      expect(SearchSort.releaseDate.hint(l10n, false), 'Newest first');

      expect(SearchSort.title.hint(l10n, true), 'A → Z');
      expect(SearchSort.title.hint(l10n, false), 'Z → A');
    });
  });

  group('decadeLabel', () {
    test('returns the correct label for each decade', () {
      expect(decadeLabel(null, l10n), 'All Time');
      expect(decadeLabel(1980, l10n), 'Older');
      expect(decadeLabel(1990, l10n), '1990s');
      expect(decadeLabel(2000, l10n), '2000s');
      expect(decadeLabel(2010, l10n), '2010s');
      expect(decadeLabel(2020, l10n), '2020s');
    });
  });

  group('decadeOf', () {
    test('returns the correct decade for each year range', () {
      expect(decadeOf(2026), 2020);
      expect(decadeOf(2015), 2010);
      expect(decadeOf(2005), 2000);
      expect(decadeOf(1995), 1990);
      expect(decadeOf(1985), 1980);
      expect(decadeOf(1970), 1980);
    });
  });

  group('SearchFilters', () {
    test('copyWith updates fields and clears decade', () {
      const filters = SearchFilters(
        type: SearchType.all,
        genres: {'Action'},
        minRating: 5,
        decade: 2010,
      );

      final updated = filters.copyWith(
        type: SearchType.movies,
        genres: {'Comedy'},
        minRating: 8,
        clearDecade: true,
      );

      expect(updated.type, SearchType.movies);
      expect(updated.genres, {'Comedy'});
      expect(updated.minRating, 8);
      expect(updated.decade, isNull);
    });

    test('activeCount returns the number of active filters', () {
      expect(const SearchFilters().activeCount, 0);

      expect(
        const SearchFilters(
          type: SearchType.movies,
          genres: {'Action'},
          minRating: 7,
          decade: 2020,
        ).activeCount,
        4,
      );
    });

    test('matches checks person, genre, rating and decade filters', () {
      GenresService.instance.setGenresForTesting(
        movies: {28: 'Action', 18: 'Drama'},
        tv: {},
      );

      const filters = SearchFilters(
        genres: {'Action'},
        minRating: 7,
        decade: 2020,
      );

      const matchingMovie = SearchResult(
        id: 1,
        type: 'movie',
        title: 'Test Movie',
        date: '2024-01-01',
        year: 2024,
        rating: 8,
        genreIds: [28],
      );

      const lowRatedMovie = SearchResult(
        id: 2,
        type: 'movie',
        title: 'Low Rated Movie',
        date: '2024-01-01',
        year: 2024,
        rating: 5,
        genreIds: [28],
      );

      const wrongGenreMovie = SearchResult(
        id: 3,
        type: 'movie',
        title: 'Wrong Genre Movie',
        date: '2024-01-01',
        year: 2024,
        rating: 8,
        genreIds: [18],
      );

      const oldMovie = SearchResult(
        id: 4,
        type: 'movie',
        title: 'Old Movie',
        date: '2015-01-01',
        year: 2015,
        rating: 8,
        genreIds: [28],
      );

      const person = SearchResult(
        id: 5,
        type: 'person',
        title: 'Test Person',
        date: '',
        rating: 0,
        genreIds: [],
      );

      expect(filters.matches(matchingMovie), isTrue);
      expect(filters.matches(lowRatedMovie), isFalse);
      expect(filters.matches(wrongGenreMovie), isFalse);
      expect(filters.matches(oldMovie), isFalse);
      expect(filters.matches(person), isFalse);
    });
  });
}
