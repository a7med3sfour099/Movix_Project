import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/details/data/episode_details.dart';

void main() {
  group('EpisodeCreditPerson', () {
    test('creates person with required fields', () {
      const person = EpisodeCreditPerson(id: 1, name: 'Actor');

      expect(person.id, 1);
      expect(person.name, 'Actor');
      expect(person.character, isNull);
      expect(person.job, isNull);
      expect(person.profile, isNull);
    });

    test('parses person from JSON', () {
      final person = EpisodeCreditPerson.fromJson({
        'id': 12,
        'name': 'Actor Name',
        'character': 'Character',
        'job': 'Actor',
      });

      expect(person.id, 12);
      expect(person.name, 'Actor Name');
      expect(person.character, 'Character');
      expect(person.job, 'Actor');
      expect(person.profile, isNull);
    });

    test('uses fallback values for missing fields', () {
      final person = EpisodeCreditPerson.fromJson({});

      expect(person.id, 0);
      expect(person.name, '');
    });
  });

  group('EpisodeDetails', () {
    test('creates episode with default values', () {
      const episode = EpisodeDetails(
        id: 1,
        name: 'Episode',
        overview: 'Overview',
      );

      expect(episode.rating, 0);
      expect(episode.guestStars, isEmpty);
      expect(episode.cast, isEmpty);
      expect(episode.crew, isEmpty);
      expect(episode.airDate, isNull);
      expect(episode.runtime, isNull);
      expect(episode.still, isNull);
    });

    test('parses episode details from JSON', () {
      final episode = EpisodeDetails.fromJson({
        'id': 100,
        'name': 'Pilot',
        'overview': 'Episode overview',
        'air_date': '2024-01-01',
        'runtime': 45,
        'vote_average': 8.5,
        'guest_stars': [
          {'id': 1, 'name': 'Guest Actor'},
        ],
        'credits': {
          'cast': [
            {'id': 2, 'name': 'Cast Actor', 'character': 'Hero'},
          ],
          'crew': [
            {'id': 3, 'name': 'Director', 'job': 'Director'},
          ],
        },
      });

      expect(episode.id, 100);
      expect(episode.name, 'Pilot');
      expect(episode.overview, 'Episode overview');
      expect(episode.airDate, '2024-01-01');
      expect(episode.runtime, 45);
      expect(episode.rating, 8.5);
      expect(episode.guestStars.single.name, 'Guest Actor');
      expect(episode.cast.single.character, 'Hero');
      expect(episode.crew.single.job, 'Director');
    });

    test('uses fallback values for missing JSON fields', () {
      final episode = EpisodeDetails.fromJson({});

      expect(episode.id, 0);
      expect(episode.name, '');
      expect(episode.overview, '');
      expect(episode.rating, 0);
      expect(episode.guestStars, isEmpty);
      expect(episode.cast, isEmpty);
      expect(episode.crew, isEmpty);
    });

    test('ignores invalid people and empty names', () {
      final episode = EpisodeDetails.fromJson({
        'guest_stars': [
          {'id': 1, 'name': 'Valid Actor'},
          {'id': 2, 'name': ''},
          'invalid',
        ],
      });

      expect(episode.guestStars.length, 1);
      expect(episode.guestStars.first.name, 'Valid Actor');
    });
  });
}
