import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/features/search/data/search_filters.dart';

class SearchFilterSheetState {
  final SearchFilters draft;
  final List<String> genres;
  final bool loadingGenres;
  final AppException? genreError;

  const SearchFilterSheetState({
    required this.draft,
    this.genres = const [],
    this.loadingGenres = false,
    this.genreError,
  });

  SearchFilterSheetState copyWith({
    SearchFilters? draft,
    List<String>? genres,
    bool? loadingGenres,
    AppException? genreError,
    bool clearGenreError = false,
  }) {
    return SearchFilterSheetState(
      draft: draft ?? this.draft,
      genres: genres ?? this.genres,
      loadingGenres: loadingGenres ?? this.loadingGenres,
      genreError: clearGenreError ? null : (genreError ?? this.genreError),
    );
  }
}

class SearchSortSheetState {
  final SearchSort sort;
  final bool ascending;

  const SearchSortSheetState({required this.sort, required this.ascending});
}
