import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/features/search/data/search_api.dart';
import 'package:movixapp/features/search/data/search_filters.dart';
import 'search_sheet_state.dart';

class SearchFilterSheetCubit extends Cubit<SearchFilterSheetState> {
  SearchFilterSheetCubit({required SearchFilters initial, required this.api})
    : super(SearchFilterSheetState(draft: initial, loadingGenres: true));

  final SearchApiDataSource api;
  int _genreRequestId = 0;

  Future<void> loadGenres() async {
    final requestId = ++_genreRequestId;
    emit(state.copyWith(loadingGenres: true, clearGenreError: true));
    final result = await api.genreNames(state.draft.type);
    if (isClosed || requestId != _genreRequestId) return;

    result.when(
      success: (genres) {
        emit(state.copyWith(genres: genres, loadingGenres: false));
      },
      failure: (exception) {
        emit(
          state.copyWith(
            loadingGenres: false,
            genreError: exception.userMessage,
          ),
        );
      },
    );
  }

  void setType(SearchType type) {
    if (type == state.draft.type) return;
    emit(
      state.copyWith(
        draft: state.draft.copyWith(type: type, genres: {}),
        genres: const [],
        loadingGenres: true,
        clearGenreError: true,
      ),
    );
    loadGenres();
  }

  void toggleGenre(String name) {
    final genres = {...state.draft.genres};
    if (!genres.remove(name)) genres.add(name);
    emit(state.copyWith(draft: state.draft.copyWith(genres: genres)));
  }

  void setDecade(int? decade) {
    emit(
      state.copyWith(
        draft: decade == null
            ? state.draft.copyWith(clearDecade: true)
            : state.draft.copyWith(decade: decade),
      ),
    );
  }

  void setMinRating(double rating) {
    emit(state.copyWith(draft: state.draft.copyWith(minRating: rating)));
  }

  void reset() {
    emit(
      state.copyWith(
        // Reset clears the sheet's filters, but not the Arabic button
        draft: SearchFilters(arabicOnly: state.draft.arabicOnly),
        genres: const [],
        loadingGenres: true,
        clearGenreError: true,
      ),
    );
    loadGenres();
  }
}

class SearchSortSheetCubit extends Cubit<SearchSortSheetState> {
  SearchSortSheetCubit({required SearchSort sort, required bool ascending})
    : super(SearchSortSheetState(sort: sort, ascending: ascending));

  void toggleDirection() {
    emit(SearchSortSheetState(sort: state.sort, ascending: !state.ascending));
  }

  void selectSort(SearchSort sort) {
    emit(SearchSortSheetState(sort: sort, ascending: state.ascending));
  }
}
