import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/library/data/library_filter.dart';

void main() {
  final movie = MediaItem(
    id: 1,
    title: 'Movie',
    year: '',
    date: '',
    type: 'movie',
    rating: '8',
  );
  final show = MediaItem(
    id: 2,
    title: 'Show',
    year: '',
    date: '',
    type: 'tv',
    rating: '9',
  );

  group('LibraryTab', () {
    test('contains favorites, watchlist, and history', () {
      expect(LibraryTab.values, [
        LibraryTab.favorites,
        LibraryTab.watchlist,
        LibraryTab.history,
      ]);
    });
  });

  group('MediaFilter', () {
    test('all includes every media type', () {
      expect(MediaFilter.all.matches(movie), isTrue);
      expect(MediaFilter.all.matches(show), isTrue);
    });

    test('movies includes only non-TV items', () {
      expect(MediaFilter.movies.matches(movie), isTrue);
      expect(MediaFilter.movies.matches(show), isFalse);
    });

    test('tv includes only TV items', () {
      expect(MediaFilter.tv.matches(show), isTrue);
      expect(MediaFilter.tv.matches(movie), isFalse);
    });

    test('has the expected display labels', () {
      expect(MediaFilter.all.label, 'All');
      expect(MediaFilter.movies.label, 'Movies');
      expect(MediaFilter.tv.label, 'TV Shows');
    });
  });
}
