import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/features/details/data/season_details.dart';

class SeasonDetailsState {
  final bool loading;
  final bool hasLoaded;
  final AppException? error;
  final SeasonDetails? details;

  const SeasonDetailsState({
    this.loading = false,
    this.hasLoaded = false,
    this.error,
    this.details,
  });

  bool get isEmpty =>
      hasLoaded &&
      !loading &&
      error == null &&
      (details == null || details!.episodes.isEmpty);

  SeasonDetailsState copyWith({
    bool? loading,
    bool? hasLoaded,
    AppException? error,
    bool clearError = false,
    SeasonDetails? details,
    bool clearDetails = false,
  }) {
    return SeasonDetailsState(
      loading: loading ?? this.loading,
      hasLoaded: hasLoaded ?? this.hasLoaded,
      error: clearError ? null : (error ?? this.error),
      details: clearDetails ? null : (details ?? this.details),
    );
  }
}
