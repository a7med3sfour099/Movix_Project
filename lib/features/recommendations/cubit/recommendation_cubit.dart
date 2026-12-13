import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/features/home/cubit/media_grid_state.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/recommendations/data/recommendation_repository.dart';
import 'package:movixapp/features/recommendations/cubit/recommendation_state.dart';

class RecommendationCubit extends Cubit<RecommendationState> {
  RecommendationCubit({RecommendationRepository? repository})
    : _repository = repository ?? RecommendationRepository(),
      super(const RecommendationState());

  final RecommendationRepository _repository;

  List<MediaItem> _favorites = [];
  List<MediaItem> _watchlist = [];
  List<MediaItem> _history = [];

  CancelToken? _cancelToken;
  int _requestGeneration = 0;

  void updateQuery(String query) {
    emit(state.copyWith(query: query));
  }

  void updateSort(GridSort sort) {
    emit(state.copyWith(sort: sort));
  }

  Future<void> loadRecommendations({
    required List<MediaItem> favorites,
    required List<MediaItem> watchlist,
    required List<MediaItem> history,
  }) async {
    _favorites = List.of(favorites);
    _watchlist = List.of(watchlist);
    _history = List.of(history);

    _cancelToken?.cancel('Superseded by a newer request');

    final cancelToken = CancelToken();
    _cancelToken = cancelToken;

    final generation = ++_requestGeneration;

    emit(state.copyWith(loading: true, clearError: true));

    try {
      final result = await _repository.getPersonalizedRecommendations(
        favorites: _favorites,
        watchlist: _watchlist,
        history: _history,
        cancelToken: cancelToken,
      );

      if (isClosed ||
          generation != _requestGeneration ||
          cancelToken.isCancelled) {
        return;
      }

      result.when(
        success: (items) {
          emit(
            state.copyWith(
              recommendations: items,
              loading: false,
              clearError: true,
            ),
          );
        },
        failure: (exception) {
          emit(state.copyWith(loading: false, error: exception));
        },
      );
    } catch (e) {
      if (isClosed ||
          generation != _requestGeneration ||
          cancelToken.isCancelled) {
        return;
      }

      emit(
        state.copyWith(
          loading: false,
          error: UnknownException(debugMessage: e.toString(), cause: e),
        ),
      );
    } finally {
      if (generation == _requestGeneration) {
        _cancelToken = null;
      }
    }
  }

  Future<void> retry() {
    return loadRecommendations(
      favorites: _favorites,
      watchlist: _watchlist,
      history: _history,
    );
  }

  void clear() {
    _requestGeneration++;

    _cancelToken?.cancel('Recommendations cleared');
    _cancelToken = null;

    emit(const RecommendationState());
  }

  @override
  Future<void> close() {
    _requestGeneration++;

    _cancelToken?.cancel('RecommendationCubit closed');
    _cancelToken = null;

    return super.close();
  }
}
