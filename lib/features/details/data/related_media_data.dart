
import 'package:movixapp/features/details/data/media_season.dart';
import 'package:movixapp/features/home/data/media_item.dart';

class RelatedMediaData {
  final List<MediaItem> movies;
  final List<MediaSeason> seasons;

  const RelatedMediaData({
    this.movies = const [],
    this.seasons = const [],
  });

  bool get isEmpty => movies.isEmpty && seasons.isEmpty;
}
