import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/onboarding/data/onboarding_data.dart';

void main() {
  group('OnboardingData', () {
    final data = OnboardingData.preset;

    test('should contain featured movie details', () {
      expect(data.featured.id, 0);
      expect(data.featured.type, 'movie');
      expect(data.featured.title, 'Avengers: Doomsday');
      expect(data.featured.year, '2026');
      expect(data.featured.runtimeMinutes, 165);
      expect(data.featured.rating, 'NR');
    });

    test('should contain featured movie overview and metadata', () {
      expect(data.featured.overview, isNotEmpty);
      expect(data.featured.date, '2026-12-18');
      expect(data.featured.language, 'English');
      expect(data.featured.genres, contains('Science Fiction'));
      expect(data.featured.status, 'Post Production');
    });

    test('should contain poster and backdrop asset paths', () {
      expect(
        data.featured.poster,
        'assets/images/onboarding_avengers_poster.jpg',
      );
      expect(
        data.featured.backdrop,
        'assets/images/onboarding_avengers_backdrop.jpg',
      );
    });

    test('should contain featured movie cast', () {
      expect(data.featured.cast, hasLength(1));
      expect(data.featured.cast.first.name, 'Robert Downey Jr.');
      expect(
        data.featured.cast.first.character,
        'Victor von Doom / Doctor Doom',
      );
      expect(
        data.featured.cast.first.image,
        'assets/images/onboarding_robert_downey.jpg',
      );
    });

    test('should contain three trending movies', () {
      expect(data.trending, hasLength(3));
      expect(
        data.trending[0].title,
        'The Hunger Games: Sunrise on the Reaping',
      );
      expect(data.trending[1].title, 'The Odyssey');
      expect(data.trending[2].title, 'Hexed');
    });

    test('should contain correct trending movie metadata', () {
      expect(data.trending[0].id, 1);
      expect(data.trending[0].genreId, 878);
      expect(data.trending[0].image, isNotEmpty);

      expect(data.trending[1].id, 2);
      expect(data.trending[1].genreId, 12);
      expect(data.trending[1].image, isNotEmpty);

      expect(data.trending[2].id, 3);
      expect(data.trending[2].date, '2026-11-25');
      expect(data.trending[2].image, isNull);
    });

    test('should use movie type for all trending items', () {
      for (final item in data.trending) {
        expect(item.type, 'movie');
      }
    });
  });
}
