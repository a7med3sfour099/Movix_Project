import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/details/data/media_details.dart';
import 'package:movixapp/features/details/data/related_media_repository.dart';

import 'related_media_state.dart';

class RelatedMediaCubit extends Cubit<RelatedMediaState> {
  RelatedMediaCubit({this._details, RelatedMediaRepository? repository})
    : _repository = repository ?? RelatedMediaRepository(),
      super(const RelatedMediaState());

  final RelatedMediaRepository _repository;

  MediaDetails? _details;
  CancelToken? _cancelToken;
  int _requestId = 0;

  void updateDetails(MediaDetails details, {bool reload = false}) {
    if (identical(_details, details)) return;

    _details = details;

    _requestId++;
    _cancelToken?.cancel();
    _cancelToken = null;

    if (reload) {
      load();
    } else {
      emit(
        state.copyWith(
          loading: false,
          hasLoaded: false,
          clearError: true,
          clearData: true,
          visibleCount: 0,
        ),
      );
    }
  }

  Future<void> load() async {
    final details = _details;
    if (details == null || isClosed) return;

    final requestId = ++_requestId;

    _cancelToken?.cancel();
    final cancelToken = CancelToken();
    _cancelToken = cancelToken;

    emit(
      state.copyWith(
        loading: true,
        hasLoaded: false,
        clearError: true,
        clearData: true,
        visibleCount: 0,
      ),
    );

    final result = await _repository.getRelatedMedia(
      details: details,
      cancelToken: cancelToken,
    );

    if (isClosed || requestId != _requestId) return;

    switch (result) {
      case Success(:final data):
        emit(
          state.copyWith(
            loading: false,
            hasLoaded: true,
            data: data,
            visibleCount: data.isEmpty
                ? 0
                : (data.movies.length + data.seasons.length).clamp(
                    0,
                    RelatedMediaState.pageSize,
                  ),
            clearError: true,
          ),
        );

      case Failure(:final exception):
        emit(
          state.copyWith(
            loading: false,
            error: exception,
            clearData: true,
            visibleCount: 0,
          ),
        );
    }
  }

  void loadMore() {
    if (isClosed || state.loading || !state.hasLoaded || !state.hasMore) {
      return;
    }

    final nextCount = (state.visibleCount + RelatedMediaState.pageSize).clamp(
      0,
      state.totalCount,
    );

    emit(state.copyWith(visibleCount: nextCount));
  }

  Future<void> retry() => load();

  @override
  Future<void> close() {
    _requestId++;
    _cancelToken?.cancel();
    return super.close();
  }
}
