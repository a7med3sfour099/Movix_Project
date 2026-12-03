import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/tmdb_config.dart';
import 'package:movixapp/features/search/data/search_result.dart';

void main() {
  group('SearchResult', () {
    test('fromJson parses movie fields accurately', () {
      final result = SearchResult.fromJson({
        'id': 101,
        'title': 'Inception',
        'poster_path': '/inception.jpg',
        'release_date': '2010-07-16',
        'vote_average': 8.8,
        'genre_ids': [28, 878],
      }, 'movie');

      expect(result.id, 101);
      expect(result.type, 'movie');
      expect(result.title, 'Inception');
      expect(result.image, TmdbConfig.posterUrl('/inception.jpg', size: 'w185'));
      expect(result.date, '2010-07-16');
      expect(result.year, 2010);
      expect(result.rating, 8.8);
      expect(result.genreIds, [28, 878]);
      expect(result.isPerson, isFalse);
    });

    test('fromJson parses TV show fields and overrides defaultType with media_type', () {
      final result = SearchResult.fromJson({
        'id': 202,
        'media_type': 'tv',
        'name': 'Breaking Bad',
        'first_air_date': '2008-01-20',
        'vote_average': 9,
        'genre_ids': [18],
      }, 'movie');

      expect(result.type, 'tv');
      expect(result.title, 'Breaking Bad');
      expect(result.date, '2008-01-20');
      expect(result.year, 2008);
      expect(result.rating, 9.0);
      expect(result.isPerson, isFalse);
    });

    test('fromJson parses person fields and knownFor titles', () {
      final result = SearchResult.fromJson({
        'id': 303,
        'media_type': 'person',
        'name': 'Bryan Cranston',
        'profile_path': '/bryan.jpg',
        'known_for_department': 'Acting',
        'gender': 2,
        'known_for': [
          {'title': 'Drive'},
          {'name': 'Breaking Bad'},
          {'title': ''},
          {'other': 'ignored'},
        ],
      }, 'multi');

      expect(result.isPerson, isTrue);
      expect(result.image, TmdbConfig.posterUrl('/bryan.jpg', size: 'w185'));
      expect(result.department, 'Acting');
      expect(result.gender, 2);
      expect(result.knownFor, ['Drive', 'Breaking Bad']);
    });

    test('fromJson handles missing, null, and malformed optional fields safely', () {
      final result = SearchResult.fromJson({
        'id': 404,
        'release_date': 'bad',
      }, 'movie');

      expect(result.title, '');
      expect(result.image, isNull);
      expect(result.date, 'bad');
      expect(result.year, isNull);
      expect(result.rating, 0.0);
      expect(result.genreIds, isEmpty);
      expect(result.department, '');
      expect(result.gender, 0);
      expect(result.knownFor, isEmpty);
    });
  });
}