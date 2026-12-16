import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/features/details/data/related_media_data.dart';

class RelatedMediaState {
  static const int pageSize = 6;

  final bool loading;
  final bool hasLoaded;
  final AppException? error;
  final RelatedMediaData data;
  final int visibleCount;

  const RelatedMediaState({
    this.loading = false,
    this.hasLoaded = false,
    this.error,
    this.data = const RelatedMediaData(),
    this.visibleCount = 0,
  });

  int get totalCount => data.movies.length + data.seasons.length;

  bool get hasItems => !data.isEmpty;

  bool get isEmpty => hasLoaded && !loading && error == null && data.isEmpty;

  bool get hasMore => visibleCount < totalCount;

  RelatedMediaState copyWith({
    bool? loading,
    bool? hasLoaded,
    AppException? error,
    bool clearError = false,
    RelatedMediaData? data,
    bool clearData = false,
    int? visibleCount,
  }) {
    return RelatedMediaState(
      loading: loading ?? this.loading,
      hasLoaded: hasLoaded ?? this.hasLoaded,
      error: clearError ? null : (error ?? this.error),
      data: clearData ? const RelatedMediaData() : (data ?? this.data),
      visibleCount: visibleCount ?? this.visibleCount,
    );
  }
}
