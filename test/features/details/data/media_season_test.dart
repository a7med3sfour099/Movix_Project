import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/details/data/media_season.dart';

void main() {
  group('MediaSeason', () {
    test('parses season data correctly', () {
      final season = MediaSeason.fromJson({
        'id': 123,
        'season_number': 2,
        'name': 'Season 2',
        'overview': 'Second season',
        'poster_path': '/season2.jpg',
        'air_date': '2009-03-08',
        'episode_count': 13,
      });

      expect(season.id, 123);
      expect(season.seasonNumber, 2);
      expect(season.name, 'Season 2');
      expect(season.overview, 'Second season');
      expect(season.poster, '/season2.jpg');
      expect(season.airDate, '2009-03-08');
      expect(season.episodeCount, 13);
    });

    test('uses defaults for optional fields', () {
      final season = MediaSeason.fromJson({'id': 123});

      expect(season.seasonNumber, 0);
      expect(season.name, '');
      expect(season.overview, '');
      expect(season.poster, isNull);
      expect(season.airDate, isNull);
      expect(season.episodeCount, 0);
    });
  });
}
