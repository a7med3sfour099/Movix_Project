import 'package:movixapp/core/network/tmdb_config.dart';

class SeasonEpisode {
  final int id;
  final int episodeNumber;
  final String name;
  final String overview;
  final String? airDate;
  final String? still;
  final int? runtime;
  final double rating;

  const SeasonEpisode({
    required this.id,
    required this.episodeNumber,
    required this.name,
    required this.overview,
    this.airDate,
    this.still,
    this.runtime,
    this.rating = 0,
  });

  factory SeasonEpisode.fromJson(Map<String, dynamic> json) {
    final stillPath = json['still_path'] as String?;

    return SeasonEpisode(
      id: json['id'] as int,
      episodeNumber: json['episode_number'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      overview: json['overview'] as String? ?? '',
      airDate: json['air_date'] as String?,
      still: stillPath == null ? null : TmdbConfig.posterUrl(stillPath),
      runtime: json['runtime'] as int?,
      rating: (json['vote_average'] as num?)?.toDouble() ?? 0,
    );
  }
}

class SeasonDetails {
  final int id;
  final int seasonNumber;
  final String name;
  final String overview;
  final String? poster;
  final String? airDate;
  final List<SeasonEpisode> episodes;

  const SeasonDetails({
    required this.id,
    required this.seasonNumber,
    required this.name,
    required this.overview,
    this.poster,
    this.airDate,
    this.episodes = const [],
  });

  factory SeasonDetails.fromJson(Map<String, dynamic> json) {
    final posterPath = json['poster_path'] as String?;

    final episodes = (json['episodes'] as List? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(SeasonEpisode.fromJson)
        .toList();

    return SeasonDetails(
      id: json['id'] as int,
      seasonNumber: json['season_number'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      overview: json['overview'] as String? ?? '',
      poster: posterPath == null ? null : TmdbConfig.posterUrl(posterPath),
      airDate: json['air_date'] as String?,
      episodes: episodes,
    );
  }
}
