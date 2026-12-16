import 'package:movixapp/core/constants/api_endpoints.dart';
import 'package:movixapp/core/network/api_service.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/core/network/tmdb_config.dart';
import 'package:movixapp/features/details/data/episode_details.dart';
import 'package:movixapp/features/details/data/media_details.dart';
import 'package:movixapp/features/details/data/season_details.dart';

class DetailsApi {
  DetailsApi({ApiService? apiService, String Function()? languageCode})
    : _apiService = apiService ?? ApiService.instance,
      _languageCode = languageCode ?? (() => 'en');

  final ApiService _apiService;
  final String Function() _languageCode;

  String get _language {
    return _languageCode() == 'ar' ? 'ar' : TmdbConfig.language;
  }

  String get _videoLanguages {
    return _languageCode() == 'ar' ? 'ar,en,null' : 'en,null';
  }

  Future<Result<EpisodeDetails>> getEpisodeDetails(
    int tvId,
    int seasonNumber,
    int episodeNumber,
  ) {
    return _apiService.get<EpisodeDetails>(
      '/tv/$tvId/season/$seasonNumber/episode/$episodeNumber',
      query: {'append_to_response': 'credits', 'language': _language},
      parser: (json) => EpisodeDetails.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Result<SeasonDetails>> getSeasonDetails(int tvId, int seasonNumber) {
    return _apiService.get<SeasonDetails>(
      ApiEndpoints.tvSeasonDetails(tvId, seasonNumber),
      query: {'language': _language},
      parser: (json) => SeasonDetails.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Result<MediaDetails>> getDetails(String type, int id) {
    final extra = type == 'tv'
        ? 'videos,aggregate_credits,content_ratings'
        : 'videos,credits,release_dates';

    return _apiService.get<MediaDetails>(
      '/$type/$id',
      query: {
        'append_to_response': extra,
        'language': _language,
        'include_video_language': _videoLanguages,
      },
      parser: (json) => MediaDetails.fromJson(json, type),
    );
  }
}
