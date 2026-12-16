class MediaSeason {
  final int id;
  final int seasonNumber;
  final String name;
  final String overview;
  final String? poster;
  final String? airDate;
  final int episodeCount;

  const MediaSeason({
    required this.id,
    required this.seasonNumber,
    required this.name,
    required this.overview,
    this.poster,
    this.airDate,
    required this.episodeCount,
  });

  factory MediaSeason.fromJson(Map<String, dynamic> json) {
    return MediaSeason(
      id: json['id'] as int,
      seasonNumber: json['season_number'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      overview: json['overview'] as String? ?? '',
      poster: json['poster_path'] as String?,
      airDate: json['air_date'] as String?,
      episodeCount: json['episode_count'] as int? ?? 0,
    );
  }
}
