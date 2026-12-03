
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/services/genres_service.dart';
import 'package:movixapp/features/search/data/search_filters.dart';
import 'package:movixapp/features/search/data/search_result.dart';

void main() {
  group('SearchSortText', () {
    test('label returns the correct text for each sort option', () {
      expect(SearchSort.popularity.label, 'Popularity');
      expect(SearchSort.rating.label, 'Rating');
      expect(SearchSort.releaseDate.label, 'Release Date');
      expect(SearchSort.title.label, 'Title');
    });

    test('hint returns the correct text based on sort direction', () {
      expect(SearchSort.popularity.hint(true), 'Least popular first');
      expect(SearchSort.popularity.hint(false), 'Most popular first');

      expect(SearchSort.rating.hint(true), '0 → 10');
      expect(SearchSort.rating.hint(false), '10 → 0');

      expect(SearchSort.releaseDate.hint(true), 'Oldest first');
      expect(SearchSort.releaseDate.hint(false), 'Newest first');

      expect(SearchSort.title.hint(true), 'A → Z');
      expect(SearchSort.title.hint(false), 'Z → A');
    });
  });

  group('decadeLabel', () {
    test('returns the correct label for each decade', () {
      expect(decadeLabel(null), 'All Time');
      expect(decadeLabel(1980), 'Older');
      expect(decadeLabel(1990), '1990s');
      expect(decadeLabel(2000), '2000s');
      expect(decadeLabel(2010), '2010s');
      expect(decadeLabel(2020), '2020s');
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
        movies: {
          28: 'Action',
          18: 'Drama',
        },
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
