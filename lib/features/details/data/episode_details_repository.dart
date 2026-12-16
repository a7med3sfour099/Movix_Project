import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/details/data/details_api.dart';
import 'package:movixapp/features/details/data/episode_details.dart';

class EpisodeDetailsRepository {
  EpisodeDetailsRepository({DetailsApi? api, String Function()? languageCode})
    : _api = api ?? DetailsApi(languageCode: languageCode);

  final DetailsApi _api;

  Future<Result<EpisodeDetails>> getEpisodeDetails({
    required int tvId,
    required int seasonNumber,
    required int episodeNumber,
  }) {
    return _api.getEpisodeDetails(tvId, seasonNumber, episodeNumber);
  }
}
