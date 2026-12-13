import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/tmdb_config.dart';

void main() {
  group('TmdbConfig', () {
    group('posterUrl', () {
      test('returns empty string when path is null', () {
        expect(TmdbConfig.posterUrl(null), '');
      });

      test('returns empty string when path is empty', () {
        expect(TmdbConfig.posterUrl(''), '');
      });

      test('returns empty string when path contains whitespace only', () {
        expect(TmdbConfig.posterUrl('   '), '');
      });

      test('builds correct URL with default size', () {
        expect(
          TmdbConfig.posterUrl('/movie.jpg'),
          '${TmdbConfig.imageBaseUrl}/w500/movie.jpg',
        );
      });

      test('normalizes path without leading slash', () {
        expect(
          TmdbConfig.posterUrl('movie.jpg'),
          '${TmdbConfig.imageBaseUrl}/w500/movie.jpg',
        );
      });

      test('trims whitespace around path', () {
        expect(
          TmdbConfig.posterUrl(' /movie.jpg '),
          '${TmdbConfig.imageBaseUrl}/w500/movie.jpg',
        );
      });

      test('uses custom image size', () {
        expect(
          TmdbConfig.posterUrl('/movie.jpg', size: 'w342'),
          '${TmdbConfig.imageBaseUrl}/w342/movie.jpg',
        );
      });
    });

    group('updateLanguage', () {
      test('sets Arabic language', () {
        TmdbConfig.updateLanguage('ar');

        expect(TmdbConfig.language, 'ar');
      });

      test('defaults to English for unsupported languages', () {
        TmdbConfig.updateLanguage('fr');

        expect(TmdbConfig.language, 'en-US');
      });
    });
  });
}
