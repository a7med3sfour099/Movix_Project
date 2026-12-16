import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/details/data/episode_details_repository.dart';

import 'episode_details_state.dart';

class EpisodeDetailsCubit extends Cubit<EpisodeDetailsState> {
  EpisodeDetailsCubit({
    required this.tvId,
    required this.seasonNumber,
    required this.episodeNumber,
    EpisodeDetailsRepository? repository,
    String Function()? languageCode,
  }) : _repository =
           repository ?? EpisodeDetailsRepository(languageCode: languageCode),
       super(const EpisodeDetailsState());

  final int tvId;
  final int seasonNumber;
  final int episodeNumber;

  final EpisodeDetailsRepository _repository;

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

    final result = await _repository.getEpisodeDetails(
      tvId: tvId,
      seasonNumber: seasonNumber,
      episodeNumber: episodeNumber,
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
