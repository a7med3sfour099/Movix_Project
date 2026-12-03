import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/library/data/library_filter.dart';

void main() {
  final movie = MediaItem(
    id: 1,
    title: 'Movie',
    year: '2026',
    date: '2026-01-01',
    type: 'movie',
    rating: '8.0',
  );

  final tv = MediaItem(
    id: 2,
    title: 'TV Show',
    year: '2026',
    date: '2026-01-01',
    type: 'tv',
    rating: '8.0',
  );

  group('MediaFilter.matches', () {
    test('all matches movies and TV shows', () {
      expect(MediaFilter.all.matches(movie), isTrue);
      expect(MediaFilter.all.matches(tv), isTrue);
    });

    test('movies matches movies only', () {
      expect(MediaFilter.movies.matches(movie), isTrue);
      expect(MediaFilter.movies.matches(tv), isFalse);
    });

    test('tv matches TV shows only', () {
      expect(MediaFilter.tv.matches(tv), isTrue);
      expect(MediaFilter.tv.matches(movie), isFalse);
    });
  });

  test('LibraryTab contains all expected tabs', () {
    expect(LibraryTab.values, [
      LibraryTab.favorites,
      LibraryTab.watchlist,
      LibraryTab.history,
    ]);
  });
}
