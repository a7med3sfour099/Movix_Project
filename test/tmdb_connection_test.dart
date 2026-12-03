import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/data/media_repository.dart';

void main() {
  group('MediaRepository tests', () {
    test('upcomingParams returns valid date range and filters', () {
      final params = MediaRepository.upcomingParams();

      expect(params, contains('primary_release_date.gte'));
      expect(params, contains('primary_release_date.lte'));
      expect(params['sort_by'], 'popularity.desc');
      expect(params['with_release_type'], '2|3');

      final startDate = DateTime.parse(
        params['primary_release_date.gte'] as String,
      );

      final endDate = DateTime.parse(
        params['primary_release_date.lte'] as String,
      );

      expect(endDate.isAfter(startDate), isTrue);
    });
  });
}
