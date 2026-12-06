import 'package:movixapp/features/home/data/media_item.dart';

class RecommendationState {
  final List<MediaItem> recommendations;
  final bool loading;
  final String? error;

  const RecommendationState({
    this.recommendations = const [],
    this.loading = false,
    this.error,
  });

  RecommendationState copyWith({
    List<MediaItem>? recommendations,
    bool? loading,
    String? error,
    bool clearError = false,
  }) {
    return RecommendationState(
      recommendations: recommendations ?? this.recommendations,
      loading: loading ?? this.loading,
      error: clearError ? null : error ?? this.error,
    );
  }
}
