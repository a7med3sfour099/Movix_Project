import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/features/home/cubit/media_grid_state.dart';
import 'package:movixapp/features/home/data/media_item.dart';

class RecommendationState {
  final List<MediaItem> recommendations;
  final bool loading;
  final AppException? error;
  final String query;
  final GridSort sort;

  const RecommendationState({
    this.recommendations = const [],
    this.loading = false,
    this.error,
    this.query = '',
    this.sort = GridSort.original,
  });

  RecommendationState copyWith({
    List<MediaItem>? recommendations,
    bool? loading,
    AppException? error,
    bool clearError = false,
    String? query,
    GridSort? sort,
  }) {
    return RecommendationState(
      recommendations: recommendations ?? this.recommendations,
      loading: loading ?? this.loading,
      error: clearError ? null : error ?? this.error,
      query: query ?? this.query,
      sort: sort ?? this.sort,
    );
  }

  List<MediaItem> get visibleRecommendations {
    final normalizedQuery = query.trim().toLowerCase();

    final filtered = normalizedQuery.isEmpty
        ? [...recommendations]
        : recommendations
              .where(
                (item) => item.title.toLowerCase().contains(normalizedQuery),
              )
              .toList();

    switch (sort) {
      case GridSort.original:
        return filtered;

      case GridSort.topRated:
        double rating(MediaItem item) => double.tryParse(item.rating) ?? -1;

        return filtered..sort((a, b) => rating(b).compareTo(rating(a)));

      case GridSort.newest:
        return filtered..sort((a, b) => b.date.compareTo(a.date));

      case GridSort.title:
        return filtered..sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
    }
  }
}
