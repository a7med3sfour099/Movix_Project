import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/details/data/season_details_repository.dart';

import 'season_details_state.dart';

class SeasonDetailsCubit extends Cubit<SeasonDetailsState> {
  SeasonDetailsCubit({
    required this.tvId,
    required this.seasonNumber,
    SeasonDetailsRepository? repository,
    String Function()? languageCode,
  }) : _repository =
           repository ?? SeasonDetailsRepository(languageCode: languageCode),
       super(const SeasonDetailsState());

  final int tvId;
  final int seasonNumber;
  final SeasonDetailsRepository _repository;

  Future<void> load() async {
    if (isClosed) return;

    emit(
      state.copyWith(
        loading: true,
        hasLoaded: false,
        clearError: true,
        clearDetails: true,
      ),
    );

    final result = await _repository.getSeasonDetails(
      tvId: tvId,
      seasonNumber: seasonNumber,
    );

    if (isClosed) return;

    switch (result) {
      case Success(:final data):
        emit(
          state.copyWith(
            loading: false,
            hasLoaded: true,
            details: data,
            clearError: true,
          ),
        );

      case Failure(:final exception):
        emit(
          state.copyWith(
            loading: false,
            hasLoaded: true,
            error: exception,
            clearDetails: true,
          ),
        );
    }
  }

  Future<void> retry() => load();
}
