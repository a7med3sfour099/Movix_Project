import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/home/data/media_item.dart';

void main() {
  group('MediaItem.fromJson', () {
    test('parses movie data correctly', () {
      final item = MediaItem.fromJson({
        'id': 123,
        'title': 'Inception',
        'release_date': '2010-07-16',
        'media_type': 'movie',
        'vote_average': 8.8,
        'genre_ids': [28, 12],
        'poster_path': '/poster.jpg',
      }, 'tv');

      expect(item.id, 123);
      expect(item.title, 'Inception');
      expect(item.year, '2010');
      expect(item.date, '2010-07-16');
      expect(item.type, 'movie');
      expect(item.rating, '4.4');
      expect(item.genreId, 28);
      expect(item.image, 'https://image.tmdb.org/t/p/w342/poster.jpg');
    });

    test('uses default type when media_type is missing', () {
      final item = MediaItem.fromJson({'id': 1, 'name': 'Breaking Bad'}, 'tv');

      expect(item.type, 'tv');
    });

    test('uses name when title is missing', () {
      final item = MediaItem.fromJson({'id': 1, 'name': 'Breaking Bad'}, 'tv');

      expect(item.title, 'Breaking Bad');
    });

    test('uses first_air_date when release_date is missing', () {
      final item = MediaItem.fromJson({
        'id': 1,
        'name': 'Breaking Bad',
        'first_air_date': '2008-01-20',
      }, 'tv');

      expect(item.date, '2008-01-20');
      expect(item.year, '2008');
    });

    test('handles missing optional fields', () {
      final item = MediaItem.fromJson({'id': 1}, 'movie');

      expect(item.title, '');
      expect(item.year, '');
      expect(item.date, '');
      expect(item.genreId, isNull);
      expect(item.image, isNull);
      expect(item.rating, 'NR');
    });

    test('handles empty genre list', () {
      final item = MediaItem.fromJson({'id': 1, 'genre_ids': []}, 'movie');

      expect(item.genreId, isNull);
    });

    test('uses profile_path when poster_path is missing', () {
      final item = MediaItem.fromJson({
        'id': 1,
        'profile_path': '/profile.jpg',
      }, 'person');

      expect(item.image, 'https://image.tmdb.org/t/p/w342/profile.jpg');
    });

    test('prefers poster_path over profile_path', () {
      final item = MediaItem.fromJson({
        'id': 1,
        'poster_path': '/poster.jpg',
        'profile_path': '/profile.jpg',
      }, 'movie');

      expect(item.image, 'https://image.tmdb.org/t/p/w342/poster.jpg');
    });

    test('extracts year only when date has at least four characters', () {
      final item = MediaItem.fromJson({
        'id': 1,
        'release_date': '202',
      }, 'movie');

      expect(item.year, '');
      expect(item.date, '202');
    });
  });
}
