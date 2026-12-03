import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/tmdb_config.dart';
import 'package:movixapp/features/actors/data/person_details.dart';

void main() {
  group('PersonDetails.fromJson', () {
    test('parses person information correctly', () {
      final person = PersonDetails.fromJson({
        'id': 10,
        'name': 'Test Actor',
        'birthday': '1990-01-01',
        'deathday': null,
        'place_of_birth': 'Cairo, Egypt',
        'biography': '  Test biography  ',
        'profile_path': '/profile.jpg',
        'popularity': 35.5,
        'also_known_as': ['Alias One', 'Alias Two'],
      });

      expect(person.id, 10);
      expect(person.name, 'Test Actor');
      expect(person.birthday, '1990-01-01');
      expect(person.deathday, isNull);
      expect(person.birthplace, 'Cairo, Egypt');
      expect(person.biography, 'Test biography');
      expect(person.image, '${TmdbConfig.imageBaseUrl}/h632/profile.jpg');
      expect(person.popularity, 35.5);
      expect(person.aliases, ['Alias One', 'Alias Two']);
    });

    test('uses defaults when optional fields are missing', () {
      final person = PersonDetails.fromJson({
        'id': 20,
        'name': 'Another Actor',
      });

      expect(person.name, 'Another Actor');
      expect(person.birthday, isNull);
      expect(person.deathday, isNull);
      expect(person.birthplace, '');
      expect(person.biography, '');
      expect(person.image, isNull);
      expect(person.popularity, 0.0);
      expect(person.aliases, isEmpty);
      expect(person.photos, isEmpty);
      expect(person.movies, isEmpty);
      expect(person.tvShows, isEmpty);
    });

    test('removes redundant middle location parts', () {
      final person = PersonDetails.fromJson({
        'id': 1,
        'place_of_birth': 'City, State, Country',
      });

      expect(person.birthplace, 'City, Country');
    });

    test('keeps location unchanged when it has two parts', () {
      final person = PersonDetails.fromJson({
        'id': 1,
        'place_of_birth': 'City, Country',
      });

      expect(person.birthplace, 'City, Country');
    });

    test('parses profile photos and skips null paths', () {
      final person = PersonDetails.fromJson({
        'id': 1,
        'images': {
          'profiles': [
            {'file_path': '/photo1.jpg'},
            {'file_path': null},
            {'file_path': '/photo2.jpg'},
          ],
        },
      });

      expect(person.photos, [
        '${TmdbConfig.imageBaseUrl}/w500/photo1.jpg',
        '${TmdbConfig.imageBaseUrl}/w500/photo2.jpg',
      ]);
    });

    test('sorts credits by popularity and separates movies from TV', () {
      final person = PersonDetails.fromJson({
        'id': 1,
        'combined_credits': {
          'cast': [
            {
              'id': 1,
              'title': 'Less Popular Movie',
              'media_type': 'movie',
              'poster_path': '/movie1.jpg',
              'popularity': 10,
              'vote_average': 7.0,
              'release_date': '2020-01-01',
              'genre_ids': [28],
            },
            {
              'id': 2,
              'name': 'Popular TV Show',
              'media_type': 'tv',
              'poster_path': '/tv.jpg',
              'popularity': 50,
              'vote_average': 8.0,
              'first_air_date': '2022-01-01',
              'genre_ids': [18],
            },
            {
              'id': 3,
              'title': 'Most Popular Movie',
              'media_type': 'movie',
              'poster_path': '/movie2.jpg',
              'popularity': 100,
              'vote_average': 9.0,
              'release_date': '2023-01-01',
              'genre_ids': [12],
            },
          ],
        },
      });

      expect(person.movies.map((movie) => movie.title).toList(), [
        'Most Popular Movie',
        'Less Popular Movie',
      ]);

      expect(person.tvShows.map((show) => show.title).toList(), [
        'Popular TV Show',
      ]);
    });

    test('filters credits without posters and talk/news genres', () {
      final person = PersonDetails.fromJson({
        'id': 1,
        'combined_credits': {
          'cast': [
            {
              'id': 1,
              'title': 'No Poster',
              'media_type': 'movie',
              'poster_path': null,
              'popularity': 100,
            },
            {
              'id': 2,
              'title': 'Talk Show',
              'media_type': 'tv',
              'poster_path': '/talk.jpg',
              'genre_ids': [10767],
              'popularity': 90,
            },
            {
              'id': 3,
              'title': 'News Show',
              'media_type': 'tv',
              'poster_path': '/news.jpg',
              'genre_ids': [10763],
              'popularity': 80,
            },
            {
              'id': 4,
              'title': 'Valid Movie',
              'media_type': 'movie',
              'poster_path': '/valid.jpg',
              'genre_ids': [28],
              'popularity': 10,
              'vote_average': 7.5,
            },
          ],
        },
      });

      expect(person.movies.length, 1);
      expect(person.movies.first.title, 'Valid Movie');
      expect(person.tvShows, isEmpty);
    });

    test('removes duplicate credits but keeps movie and TV IDs separate', () {
      final person = PersonDetails.fromJson({
        'id': 1,
        'combined_credits': {
          'cast': [
            {
              'id': 5,
              'title': 'Movie Duplicate',
              'media_type': 'movie',
              'poster_path': '/movie1.jpg',
              'popularity': 10,
              'vote_average': 7.0,
            },
            {
              'id': 5,
              'title': 'Movie Duplicate',
              'media_type': 'movie',
              'poster_path': '/movie2.jpg',
              'popularity': 20,
              'vote_average': 8.0,
            },
            {
              'id': 5,
              'name': 'TV With Same ID',
              'media_type': 'tv',
              'poster_path': '/tv.jpg',
              'popularity': 15,
              'vote_average': 9.0,
            },
          ],
        },
      });

      expect(person.movies.length, 1);
      expect(person.movies.first.title, 'Movie Duplicate');
      expect(person.tvShows.length, 1);
      expect(person.tvShows.first.title, 'TV With Same ID');
    });
  });
}
