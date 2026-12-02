import 'package:movixapp/core/constants/api_endpoints.dart';

enum ActorSort {
  popular('Most popular', ApiEndpoints.popularActors),
  trendingDay('Trending today', ApiEndpoints.trendingActorsDay),
  trendingWeek('Trending this week', ApiEndpoints.trendingActorsWeek);

  final String label;
  final String path;
  const ActorSort(this.label, this.path);
}