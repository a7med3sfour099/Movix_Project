import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/constants/api_endpoints.dart';
import 'package:movixapp/features/actors/data/actor_sort.dart';

void main() {
  group('ActorSort', () {
    test('has correct labels', () {
      expect(ActorSort.popular.label, 'Most popular');
      expect(ActorSort.trendingDay.label, 'Trending today');
      expect(ActorSort.trendingWeek.label, 'Trending this week');
    });

    test('uses correct API endpoints', () {
      expect(ActorSort.popular.path, ApiEndpoints.popularActors);
      expect(ActorSort.trendingDay.path, ApiEndpoints.trendingActorsDay);
      expect(ActorSort.trendingWeek.path, ApiEndpoints.trendingActorsWeek);
    });

    test('contains exactly three sorting options', () {
      expect(ActorSort.values.length, 3);
    });
  });
}
