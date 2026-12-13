import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/features/details/data/media_details.dart';

class MediaDetailsState {
  final bool loading;
  final AppException? error;
  final MediaDetails? details;
  final int selectedTab;

  const MediaDetailsState({
    this.loading = false,
    this.error,
    this.details,
    this.selectedTab = 0,
  });

  MediaDetailsState copyWith({
    bool? loading,
    AppException? error,
    bool clearError = false,
    MediaDetails? details,
    bool clearDetails = false,
    int? selectedTab,
  }) {
    return MediaDetailsState(
      loading: loading ?? this.loading,
      error: clearError ? null : (error ?? this.error),
      details: clearDetails ? null : (details ?? this.details),
      selectedTab: selectedTab ?? this.selectedTab,
    );
  }
}
