import 'package:movixapp/core/network/tmdb_config.dart';

class EpisodeCreditPerson {
  final int id;
  final String name;
  final String? character;
  final String? job;
  final String? profile;

  const EpisodeCreditPerson({
    required this.id,
    required this.name,
    this.character,
    this.job,
    this.profile,
  });

  factory EpisodeCreditPerson.fromJson(Map<String, dynamic> json) {
    final profilePath = json['profile_path'] as String?;

    return EpisodeCreditPerson(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      character: json['character'] as String?,
      job: json['job'] as String?,
      profile: profilePath == null
          ? null
          : TmdbConfig.posterUrl(profilePath, size: 'w185'),
    );
  }
}

class EpisodeDetails {
  final int id;
  final String name;
  final String overview;
  final String? airDate;
  final String? still;
  final int? runtime;
  final double rating;
  final List<EpisodeCreditPerson> guestStars;
  final List<EpisodeCreditPerson> cast;
  final List<EpisodeCreditPerson> crew;

  const EpisodeDetails({
    required this.id,
    required this.name,
    required this.overview,
    this.airDate,
    this.still,
    this.runtime,
    this.rating = 0,
    this.guestStars = const [],
    this.cast = const [],
    this.crew = const [],
  });

  factory EpisodeDetails.fromJson(Map<String, dynamic> json) {
    List<EpisodeCreditPerson> parsePeople(dynamic value) {
      if (value is! List) return [];

      return value
          .whereType<Map<String, dynamic>>()
          .map(EpisodeCreditPerson.fromJson)
          .where((person) => person.name.isNotEmpty)
          .toList();
    }

    final credits = json['credits'] as Map<String, dynamic>? ?? {};
    final stillPath = json['still_path'] as String?;

    return EpisodeDetails(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      overview: json['overview'] as String? ?? '',
      airDate: json['air_date'] as String?,
      still: stillPath == null ? null : TmdbConfig.posterUrl(stillPath),
      runtime: json['runtime'] as int?,
      rating: (json['vote_average'] as num?)?.toDouble() ?? 0,
      guestStars: parsePeople(json['guest_stars']),
      cast: parsePeople(credits['cast']),
      crew: parsePeople(credits['crew']),
    );
  }
}
