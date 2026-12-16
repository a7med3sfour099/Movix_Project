import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/details/data/season_details.dart';

void main() {
  group('SeasonEpisode', () {
    test('creates episode with default values', () {
      const episode = SeasonEpisode(
        id: 1,
        episodeNumber: 1,
        name: 'Episode',
        overview: 'Overview',
      );

      expect(episode.rating, 0);
      expect(episode.airDate, isNull);
      expect(episode.still, isNull);
      expect(episode.runtime, isNull);
    });

    test('parses episode from JSON', () {
      final episode = SeasonEpisode.fromJson({
        'id': 10,
        'episode_number': 2,
        'name': 'Second Episode',
        'overview': 'Episode overview',
        'air_date': '2024-02-01',
        'runtime': 40,
        'vote_average': 8.2,
      });

      expect(episode.id, 10);
      expect(episode.episodeNumber, 2);
      expect(episode.name, 'Second Episode');
      expect(episode.overview, 'Episode overview');
      expect(episode.airDate, '2024-02-01');
      expect(episode.runtime, 40);
      expect(episode.rating, 8.2);
    });

    test('uses fallback values for optional JSON fields', () {
      final episode = SeasonEpisode.fromJson({'id': 20});

      expect(episode.episodeNumber, 0);
      expect(episode.name, '');
      expect(episode.overview, '');
      expect(episode.rating, 0);
    });
  });

  group('SeasonDetails', () {
    test('creates season with default values', () {
      const season = SeasonDetails(
        id: 1,
        seasonNumber: 1,
        name: 'Season 1',
        overview: 'Overview',
      );

      expect(season.episodes, isEmpty);
      expect(season.poster, isNull);
      expect(season.airDate, isNull);
    });

    test('parses season and episodes from JSON', () {
      final season = SeasonDetails.fromJson({
        'id': 100,
        'season_number': 2,
        'name': 'Season Two',
        'overview': 'Season overview',
        'air_date': '2024-01-01',
        'episodes': [
          {
            'id': 11,
            'episode_number': 1,
            'name': 'First Episode',
            'overview': 'First overview',
          },
          {
            'id': 12,
            'episode_number': 2,
            'name': 'Second Episode',
            'overview': 'Second overview',
          },
        ],
      });

      expect(season.id, 100);
      expect(season.seasonNumber, 2);
      expect(season.name, 'Season Two');
      expect(season.overview, 'Season overview');
      expect(season.airDate, '2024-01-01');
      expect(season.episodes.length, 2);
      expect(season.episodes.first.name, 'First Episode');
      expect(season.episodes.last.episodeNumber, 2);
    });

    test('handles missing episodes list', () {
      final season = SeasonDetails.fromJson({'id': 5, 'name': 'Season'});

      expect(season.episodes, isEmpty);
      expect(season.seasonNumber, 0);
      expect(season.overview, '');
    });

    test('ignores invalid episode entries', () {
      final season = SeasonDetails.fromJson({
        'id': 5,
        'episodes': [
          {
            'id': 11,
            'episode_number': 1,
            'name': 'Valid Episode',
            'overview': '',
          },
          'invalid',
        ],
      });

      expect(season.episodes.length, 1);
      expect(season.episodes.first.id, 11);
    });
  });
}
