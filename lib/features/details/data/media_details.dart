import 'package:movixapp/core/network/tmdb_config.dart';
import 'package:movixapp/core/rating_calc.dart';
import 'package:movixapp/features/details/data/cast_member.dart';
import 'package:movixapp/features/details/data/media_season.dart';

class MediaDetails {
  final int id;
  final String type;
  final String title;
  final String overview;
  final String date;
  final String year;
  final int runtimeMinutes;
  final int numberOfSeasons;
  final String rating;
  final double rawRating;
  final int voteCount;
  final String certification;
  final String language;
  final List<String> genres;
  final String? poster;
  final String? backdrop;
  final String? trailerKey;
  final List<CastMember> cast;
  final String status;
  final int? collectionId;
  final String? collectionName;
  final List<MediaSeason> seasons;

  const MediaDetails({
    required this.id,
    required this.type,
    required this.title,
    required this.overview,
    required this.date,
    required this.year,
    this.runtimeMinutes = 0,
    this.numberOfSeasons = 0,
    required this.rating,
    required this.rawRating,
    required this.voteCount,
    required this.certification,
    required this.language,
    required this.genres,
    required this.poster,
    required this.backdrop,
    required this.trailerKey,
    required this.cast,
    required this.status,
    this.collectionId,
    this.collectionName,
    this.seasons = const [],
  });

  bool get isTv => type == 'tv';

  /// Not released yet (future date, or TMDB says it is still planned).
  bool get isUnreleased {
    const planned = ['Planned', 'In Production', 'Post Production', 'Rumored'];
    return planned.contains(status) ||
        (DateTime.tryParse(date)?.isAfter(DateTime.now()) ?? false);
  }

  factory MediaDetails.fromJson(Map<String, dynamic> json, String type) {
    final tv = type == 'tv';
    final date = (tv ? json['first_air_date'] : json['release_date']) ?? '';

    // runtime: movie -> "2h 46m", tv -> "3 Seasons"
    final runtimeMinutes = tv ? 0 : (json['runtime'] as int? ?? 0);
    final numberOfSeasons = tv ? (json['number_of_seasons'] as int? ?? 0) : 0;

    final languages = json['spoken_languages'] as List? ?? [];
    final language = languages.isEmpty
        ? ''
        : (languages.first['english_name'] ?? '') as String;

    final cast = <CastMember>[];
    final credits = tv ? json['aggregate_credits'] : json['credits'];
    for (final raw in (credits?['cast'] as List? ?? [])) {
      cast.add(CastMember.fromJson(raw));
    }

    final poster = json['poster_path'];
    final backdrop = json['backdrop_path'];

    final collection = json['belongs_to_collection'] as Map<String, dynamic>?;
    final seasons = tv
        ? (json['seasons'] as List? ?? [])
              .whereType<Map<String, dynamic>>()
              .map(MediaSeason.fromJson)
              .where((season) => season.seasonNumber > 0)
              .toList()
        : <MediaSeason>[];

    return MediaDetails(
      id: json['id'] as int,
      type: type,
      title: (tv ? json['name'] : json['title']) ?? '',
      overview: json['overview'] ?? '',
      date: date,
      year: date.length >= 4 ? date.substring(0, 4) : '',
      runtimeMinutes: runtimeMinutes,
      numberOfSeasons: numberOfSeasons,
      rating: formatRating((json['vote_average'] ?? 0).toDouble()),
      rawRating: (json['vote_average'] ?? 0).toDouble(),
      voteCount: json['vote_count'] as int? ?? 0,
      certification: _certification(json, tv),
      language: language,
      genres: [
        for (final g in (json['genres'] as List? ?? [])) g['name'] as String,
      ],
      poster: poster == null
          ? null
          : TmdbConfig.posterUrl(poster, size: 'w500'),
      backdrop: backdrop == null
          ? null
          : TmdbConfig.posterUrl(backdrop, size: 'w1280'),
      trailerKey: _trailerKey(json['videos']?['results'] as List? ?? []),
      cast: cast,
      status: json['status'] ?? '',
      collectionId: collection?['id'] as int?,
      collectionName: collection?['name'] as String?,
      seasons: seasons,
    );
  }

  /// Prefers an official YouTube Trailer, then any Trailer, then a Teaser.
  static String? _trailerKey(List videos) {
    final youtube = videos.where((v) => v['site'] == 'YouTube').toList();
    for (final type in ['Trailer', 'Teaser']) {
      final ofType = youtube.where((v) => v['type'] == type).toList();
      if (ofType.isEmpty) continue;
      final official = ofType.where((v) => v['official'] == true);
      return (official.isNotEmpty ? official.first : ofType.first)['key'];
    }
    return null;
  }

  /// US certification (PG-13, TV-MA...), or empty when TMDB has none.
  static String _certification(Map<String, dynamic> json, bool tv) {
    if (tv) {
      for (final r in (json['content_ratings']?['results'] as List? ?? [])) {
        if (r['iso_3166_1'] == 'US') return r['rating'] ?? '';
      }
      return '';
    }
    for (final c in (json['release_dates']?['results'] as List? ?? [])) {
      if (c['iso_3166_1'] != 'US') continue;
      for (final r in (c['release_dates'] as List? ?? [])) {
        final cert = r['certification'] as String? ?? '';
        if (cert.isNotEmpty) return cert;
      }
    }
    return '';
  }
}
