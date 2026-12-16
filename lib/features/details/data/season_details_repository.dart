import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/details/data/details_api.dart';
import 'package:movixapp/features/details/data/season_details.dart';

class SeasonDetailsRepository {
  SeasonDetailsRepository({DetailsApi? api, String Function()? languageCode})
    : _api = api ?? DetailsApi(languageCode: languageCode);

  final DetailsApi _api;

  Future<Result<SeasonDetails>> getSeasonDetails({
    required int tvId,
    required int seasonNumber,
  }) {
    return _api.getSeasonDetails(tvId, seasonNumber);
  }
}
