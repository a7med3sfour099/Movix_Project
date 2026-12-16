import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/features/details/data/episode_details.dart';

class EpisodeDetailsState {
  final bool loading;
  final bool hasLoaded;
  final AppException? error;
  final EpisodeDetails? details;

  const EpisodeDetailsState({
    this.loading = false,
    this.hasLoaded = false,
    this.error,
    this.details,
  });

  EpisodeDetailsState copyWith({
    bool? loading,
    bool? hasLoaded,
    AppException? error,
    bool clearError = false,
    EpisodeDetails? details,
    bool clearDetails = false,
  }) {
    return EpisodeDetailsState(
      loading: loading ?? this.loading,
      hasLoaded: hasLoaded ?? this.hasLoaded,
      error: clearError ? null : (error ?? this.error),
      details: clearDetails ? null : (details ?? this.details),
    );
  }
}
