import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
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

  int _requestGeneration = 0;

  Future<void> loadRecommendations({
    required List<MediaItem> favorites,
    required List<MediaItem> watchlist,
    required List<MediaItem> history,
  }) async {
    _favorites = List.of(favorites);
    _watchlist = List.of(watchlist);
    _history = List.of(history);

    final generation = ++_requestGeneration;

    emit(state.copyWith(loading: true, clearError: true));

    try {
      final result = await _repository.getPersonalizedRecommendations(
        favorites: _favorites,
        watchlist: _watchlist,
        history: _history,
      );

      if (isClosed || generation != _requestGeneration) return;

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
      if (isClosed || generation != _requestGeneration) return;

      emit(
        state.copyWith(
          loading: false,
          error: UnknownException(debugMessage: e.toString(), cause: e),
        ),
      );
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

    emit(const RecommendationState());
  }
}
