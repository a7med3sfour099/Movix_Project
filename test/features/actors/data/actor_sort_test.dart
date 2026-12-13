import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/constants/api_endpoints.dart';
import 'package:movixapp/features/actors/data/actor_sort.dart';

void main() {
  group('ActorSort', () {
    test('uses correct API endpoints', () {
      expect(ActorSort.popular.path, ApiEndpoints.popularActors);
      expect(ActorSort.trendingDay.path, ApiEndpoints.trendingActorsDay);
      expect(ActorSort.trendingWeek.path, ApiEndpoints.trendingActorsWeek);
    });

    test('contains exactly three sorting options', () {
      expect(ActorSort.values.length, 3);
    });

    test('contains all expected sorting options', () {
      expect(
        ActorSort.values,
        containsAll([
          ActorSort.popular,
          ActorSort.trendingDay,
          ActorSort.trendingWeek,
        ]),
      );
    });
  });
}
