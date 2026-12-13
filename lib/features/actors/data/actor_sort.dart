import 'package:movixapp/core/constants/api_endpoints.dart';

enum ActorSort {
  popular(ApiEndpoints.popularActors),
  trendingDay(ApiEndpoints.trendingActorsDay),
  trendingWeek(ApiEndpoints.trendingActorsWeek);

  final String path;
  const ActorSort(this.path);
}