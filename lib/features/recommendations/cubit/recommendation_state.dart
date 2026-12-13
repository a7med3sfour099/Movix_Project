import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/features/home/data/media_item.dart';

class RecommendationState {
  final List<MediaItem> recommendations;
  final bool loading;
  final AppException? error;

  const RecommendationState({
    this.recommendations = const [],
    this.loading = false,
    this.error,
  });

  RecommendationState copyWith({
    List<MediaItem>? recommendations,
    bool? loading,
    AppException? error,
    bool clearError = false,
  }) {
    return RecommendationState(
      recommendations: recommendations ?? this.recommendations,
      loading: loading ?? this.loading,
      error: clearError ? null : error ?? this.error,
    );
  }
}
