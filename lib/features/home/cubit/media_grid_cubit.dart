import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/core/data/media_repository.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/home/cubit/media_grid_state.dart';
import 'package:movixapp/features/home/data/media_item.dart';

typedef PageFetcher = Future<Result<PageResult>> Function(int page);

class MediaGridCubit extends Cubit<MediaGridState> {
  final PageFetcher fetch;

  int _page = 1;
  int _requestId = 0;
  bool _filling = false;

  String _query = '';
  GridSort _sort = GridSort.original;

  final TextEditingController searchController = TextEditingController();
  Timer? _searchDebounce;

  GridSort get sort => _sort;

  bool _apiHasMore = false;

  bool get _sortLimitReached =>
      _sort != GridSort.original && _page >= _maxFillPages;

  static const _maxFillPages = 10;

  // Avoid excessive requests when several consecutive pages are empty.
  static const _maxEmptyPagesPerLoad = 5;

  MediaGridCubit(this.fetch) : super(MediaGridInitial());

  Future<void> load() async {
    final id = ++_requestId;
    _page = 1;
    _apiHasMore = false;

    emit(MediaGridLoading());

    final result = await fetch(1);

    if (id != _requestId || isClosed) return;

    switch (result) {
      case Success(:final data):
        _apiHasMore = data.hasMore;

        emit(
          MediaGridLoaded(
            items: data.items,
            hasMore: data.hasMore,
            query: _query,
            sort: _sort,
          ),
        );

        // If the first page is empty, try the next pages automatically.
        if (data.items.isEmpty && data.hasMore) {
          await loadMore();
        }

        await _fillIfNeeded();

      case Failure(:final exception):
        emit(MediaGridFailure(exception.userMessage));
    }
  }

  Future<void> loadMore() async {
    final current = state;

    if (current is! MediaGridLoaded) return;
    if (current.loadingMore || !current.hasMore) return;

    final id = _requestId;

    var latest = current.copyWith(loadingMore: true, clearLoadMoreError: true);

    emit(latest);

    var attempts = 0;

    while (attempts < _maxEmptyPagesPerLoad) {
      final result = await fetch(_page + 1);

      if (id != _requestId || isClosed) return;

      final currentState = state;
      if (currentState is! MediaGridLoaded) return;

      latest = currentState;

      switch (result) {
        case Success(:final data):
          _page++;
          attempts++;
          _apiHasMore = data.hasMore;

          final merged = _merge(latest.items, data.items);
          final hasNewItems = merged.length > latest.items.length;

          if (hasNewItems || !_apiHasMore || _sortLimitReached) {
            emit(
              latest.copyWith(
                items: merged,
                hasMore: _apiHasMore && !_sortLimitReached,
                loadingMore: false,
              ),
            );
            return;
          }

          // No new items: continue to the next page.
          break;

        case Failure(:final exception):
          emit(
            latest.copyWith(
              loadingMore: false,
              hasMore: _apiHasMore && !_sortLimitReached,
              loadMoreError: exception.userMessage,
            ),
          );
          return;
      }
    }

    // We reached the empty-page scan limit.
    emit(
      latest.copyWith(
        loadingMore: false,
        hasMore: _apiHasMore && !_sortLimitReached,
      ),
    );
  }

  void showSearching() {
    final current = state;
    if (current is MediaGridLoaded) {
      emit(current.copyWith(searching: true));
    }
  }

  void setQuery(String text) {
    _searchDebounce?.cancel();
    _query = text.trim();

    final current = state;

    if (current is MediaGridLoaded) {
      emit(current.copyWith(query: _query, searching: false));
    }

    _fillIfNeeded();
  }

  void debounceQuery(String text, Duration delay) {
    _searchDebounce?.cancel();

    if (text.trim().isNotEmpty) {
      showSearching();
    }

    _searchDebounce = Timer(delay, () => setQuery(text));
  }

  void submitQuery(String text) {
    _searchDebounce?.cancel();
    setQuery(text);
  }

  void setSort(GridSort sort) {
    _sort = sort;

    final current = state;

    if (current is MediaGridLoaded) {
      emit(
        current.copyWith(
          sort: sort,
          hasMore: _apiHasMore && !_sortLimitReached,
        ),
      );
    }

    _fillIfNeeded();
  }

  Future<void> _fillIfNeeded() async {
    if (_filling) return;

    _filling = true;

    final first = state;

    final showLoading =
        _sort != GridSort.original &&
        first is MediaGridLoaded &&
        first.hasMore &&
        _page < _maxFillPages;

    if (showLoading) {
      emit(first.copyWith(searching: true));
    }

    try {
      while (!isClosed && (_query.isNotEmpty || _sort != GridSort.original)) {
        final current = state;

        if (current is! MediaGridLoaded ||
            !current.hasMore ||
            current.loadMoreError != null ||
            _page >= _maxFillPages) {
          break;
        }

        if (current.loadingMore) {
          await Future.delayed(const Duration(milliseconds: 150));
          continue;
        }

        await loadMore();
      }
    } finally {
      _filling = false;

      final now = state;

      if (showLoading && now is MediaGridLoaded && now.searching) {
        emit(now.copyWith(searching: false));
      }
    }
  }

  List<MediaItem> _merge(List<MediaItem> old, List<MediaItem> added) {
    final seen = old.map((item) => '${item.type}-${item.id}').toSet();

    return [
      ...old,
      ...added.where((item) => seen.add('${item.type}-${item.id}')),
    ];
  }

  @override
  Future<void> close() {
    _searchDebounce?.cancel();
    searchController.dispose();
    return super.close();
  }
}
