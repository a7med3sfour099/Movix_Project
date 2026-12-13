import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/details/data/media_details.dart';

void main() {
  group('MediaDetails.fromJson', () {
    test('parses movie details, runtime, certification, cast, and trailer', () {
      final details = MediaDetails.fromJson({
        'id': 101,
        'title': 'Example Movie',
        'overview': 'A test overview.',
        'release_date': '2022-10-12',
        'runtime': 146,
        'vote_average': 8.2,
        'vote_count': 1234,
        'status': 'Released',
        'spoken_languages': [
          {'english_name': 'English'},
        ],
        'genres': [
          {'name': 'Drama'},
        ],
        'poster_path': '/poster.jpg',
        'backdrop_path': '/backdrop.jpg',
        'release_dates': {
          'results': [
            {
              'iso_3166_1': 'US',
              'release_dates': [
                {'certification': 'PG-13'},
              ],
            },
          ],
        },
        'credits': {
          'cast': [
            {'id': 1, 'name': 'Actor', 'character': 'Hero'},
          ],
        },
        'videos': {
          'results': [
            {
              'site': 'YouTube',
              'type': 'Trailer',
              'official': false,
              'key': 'unofficial',
            },
            {
              'site': 'YouTube',
              'type': 'Trailer',
              'official': true,
              'key': 'official',
            },
          ],
        },
      }, 'movie');

      expect(details.isTv, isFalse);
      expect(details.title, 'Example Movie');
      expect(details.year, '2022');
      expect(details.runtimeMinutes, 146);
      expect(details.certification, 'PG-13');
      expect(details.language, 'English');
      expect(details.genres, ['Drama']);
      expect(details.voteCount, 1234);
      expect(details.cast.single.character, 'Hero');
      expect(details.trailerKey, 'official');
      expect(details.poster, isNotNull);
      expect(details.backdrop, isNotNull);
      expect(details.isUnreleased, isFalse);
    });

    test('parses TV details and uses aggregate cast role', () {
      final details = MediaDetails.fromJson({
        'id': 202,
        'name': 'Example Series',
        'first_air_date': '2024-01-03',
        'number_of_seasons': 1,
        'status': 'Returning Series',
        'content_ratings': {
          'results': [
            {'iso_3166_1': 'GB', 'rating': '15'},
            {'iso_3166_1': 'US', 'rating': 'TV-MA'},
          ],
        },
        'aggregate_credits': {
          'cast': [
            {
              'id': 2,
              'name': 'TV Actor',
              'roles': [
                {'character': 'Detective'},
              ],
            },
          ],
        },
      }, 'tv');

      expect(details.isTv, isTrue);
      expect(details.title, 'Example Series');
      expect(details.numberOfSeasons, 1);
      expect(details.certification, 'TV-MA');
      expect(details.cast.single.character, 'Detective');
    });

    test('uses empty values when optional data is missing', () {
      final details = MediaDetails.fromJson({'id': 303}, 'movie');

      expect(details.title, '');
      expect(details.year, '');
      expect(details.runtimeMinutes, 0);
      expect(details.rating, 'NR');
      expect(details.genres, isEmpty);
      expect(details.cast, isEmpty);
      expect(details.trailerKey, isNull);
      expect(details.certification, '');
      expect(details.isUnreleased, isFalse);
    });

    test('marks planned or future titles unreleased', () {
      final planned = MediaDetails.fromJson({
        'id': 404,
        'status': 'Planned',
      }, 'movie');
      final futureDate = MediaDetails.fromJson({
        'id': 405,
        'release_date': '2999-01-01',
        'status': 'Released',
      }, 'movie');

      expect(planned.isUnreleased, isTrue);
      expect(futureDate.isUnreleased, isTrue);
    });
  });
}
