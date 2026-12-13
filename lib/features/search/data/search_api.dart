import 'package:dio/dio.dart';
import 'package:movixapp/core/constants/api_endpoints.dart';
import 'package:movixapp/core/network/api_service.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/core/services/genres_service.dart';
import 'package:movixapp/features/search/data/search_filters.dart';
import 'package:movixapp/features/search/data/search_result.dart';

typedef _SearchPage = ({List<SearchResult> results, int totalPages});

abstract interface class SearchApiDataSource {
  Future<Result<List<SearchResult>>> search(
    String query,
    SearchType type, {
    int maxPages = 5,
    CancelToken? cancelToken,
  });

  Future<Result<List<SearchResult>>> discover(
    SearchFilters filters, {
    int maxPages = 5,
    CancelToken? cancelToken,
  });
  Future<Result<List<String>>> genreNames(SearchType type);
}

class SearchApi implements SearchApiDataSource {
  String _tmdbLanguage(String languageCode) {
    return switch (languageCode) {
      'ar' => 'ar',
      _ => 'en-US',
    };
  }

  SearchApi({
    ApiService? api,
    GenresService? genresService,
    String Function()? languageCode,
  }) : _api = api ?? ApiService.instance,
       _genresService = genresService ?? GenresService.instance,
       _languageCode = languageCode ?? (() => 'en');

  final ApiService _api;
  final GenresService _genresService;
  final String Function() _languageCode;

  @override
  Future<Result<List<SearchResult>>> search(
    String query,
    SearchType type, {
    int maxPages = 5,
    CancelToken? cancelToken,
  }) async {
    final genresResult = await _genresService.ensureLoaded(
      languageCode: _languageCode(),
    );

    if (genresResult case Failure(:final exception)) {
      return Failure(exception);
    }

    final path = switch (type) {
      SearchType.all => ApiEndpoints.searchMulti,
      SearchType.movies => ApiEndpoints.searchMovies,
      SearchType.tv => ApiEndpoints.searchTvShows,
    };

    final defaultType = type == SearchType.tv ? 'tv' : 'movie';

    final first = await _fetchPage(
      path,
      query: query,
      page: 1,
      defaultType: defaultType,
      cancelToken: cancelToken,
    );

    if (first case Failure(:final exception)) {
      return Failure(exception);
    }

    final firstPage = (first as Success<_SearchPage>).data;
    final pageLimit = maxPages < 1 ? 1 : maxPages;
    final lastPage = firstPage.totalPages < pageLimit
        ? firstPage.totalPages
        : pageLimit;

    final rest = await Future.wait([
      for (var page = 2; page <= lastPage; page++)
        _fetchPage(
          path,
          query: query,
          page: page,
          defaultType: defaultType,
          cancelToken: cancelToken,
        ),
    ]);

    final results = <SearchResult>[];
    final seen = <String>{};

    void addResults(List<SearchResult> items) {
      for (final result in items) {
        if (result.type != 'movie' &&
            result.type != 'tv' &&
            result.type != 'person') {
          continue;
        }

        if (seen.add('${result.type}-${result.id}')) {
          results.add(result);
        }
      }
    }

    addResults(firstPage.results);

    for (final response in rest) {
      if (response case Failure(:final exception)) {
        return Failure(exception);
      }

      addResults((response as Success<_SearchPage>).data.results);
    }

    return Success(results);
  }

  @override
  Future<Result<List<SearchResult>>> discover(
    SearchFilters filters, {
    int maxPages = 5,
    CancelToken? cancelToken,
  }) async {
    final genresResult = await _genresService.ensureLoaded(
      languageCode: _languageCode(),
    );

    if (genresResult case Failure(:final exception)) {
      return Failure(exception);
    }

    final types = switch (filters.type) {
      SearchType.all => ['movie', 'tv'],
      SearchType.movies => ['movie'],
      SearchType.tv => ['tv'],
    };

    final lists = await Future.wait([
      for (final type in types)
        _discoverType(type, filters, maxPages, cancelToken: cancelToken),
    ]);

    final results = <SearchResult>[];
    final seen = <String>{};

    for (final response in lists) {
      if (response case Failure(:final exception)) {
        return Failure(exception);
      }
    }

    final successfulLists = [
      for (final response in lists)
        (response as Success<List<SearchResult>>).data,
    ];

    // Mix movies and TV shows while preserving their individual order.
    final longest = successfulLists.fold<int>(
      0,
      (max, list) => list.length > max ? list.length : max,
    );

    for (var i = 0; i < longest; i++) {
      for (final list in successfulLists) {
        if (i >= list.length) continue;

        final result = list[i];
        if (seen.add('${result.type}-${result.id}')) {
          results.add(result);
        }
      }
    }

    return Success(results);
  }

  Future<Result<Map<String, int>>> _idsByName(String type) async {
    final genres = _genresService.forType(type);

    return Success({
      for (final entry in genres.entries) entry.value: entry.key,
    });
  }

  Future<Result<List<SearchResult>>> _discoverType(
    String type,
    SearchFilters filters,
    int maxPages, {
    CancelToken? cancelToken,
  }) async {
    final params = <String, dynamic>{
      'sort_by': 'popularity.desc',
      'include_adult': false,
    };

    if (filters.genres.isNotEmpty) {
      final idsResult = await _idsByName(type);

      if (idsResult case Failure(:final exception)) {
        return Failure(exception);
      }

      final ids = (idsResult as Success<Map<String, int>>).data;
      final wanted = [
        for (final name in filters.genres)
          if (ids[name] != null) ids[name]!,
      ];

      if (wanted.isEmpty) return const Success([]);

      params['with_genres'] = wanted.join('|');
    }

    // Arabic button: ask TMDB only for titles whose original language is Arabic
    if (filters.arabicOnly) {
      params['with_original_language'] = 'ar';
    }

    if (filters.minRating > 0) {
      params['vote_average.gte'] = filters.minRating;
      params['vote_count.gte'] = 50;
    }

    final decade = filters.decade;

    if (decade != null) {
      final field = type == 'movie' ? 'primary_release_date' : 'first_air_date';

      if (decade == 1980) {
        params['$field.lte'] = '1989-12-31';
      } else {
        params['$field.gte'] = '$decade-01-01';
        params['$field.lte'] = '${decade + 9}-12-31';
      }
    }

    final path = type == 'movie'
        ? ApiEndpoints.discoverMovies
        : ApiEndpoints.discoverTvShows;

    final first = await _fetchPage(
      path,
      query: null,
      page: 1,
      defaultType: type,
      params: params,
      cancelToken: cancelToken,
    );

    if (first case Failure(:final exception)) {
      return Failure(exception);
    }

    final firstPage = (first as Success<_SearchPage>).data;
    final pageLimit = maxPages < 1 ? 1 : maxPages;
    final lastPage = firstPage.totalPages < pageLimit
        ? firstPage.totalPages
        : pageLimit;

    final rest = await Future.wait([
      for (var page = 2; page <= lastPage; page++)
        _fetchPage(
          path,
          query: null,
          page: page,
          defaultType: type,
          params: params,
          cancelToken: cancelToken,
        ),
    ]);

    final results = <SearchResult>[];
    final seen = <String>{};

    void addResults(List<SearchResult> items) {
      for (final result in items) {
        if (seen.add('${result.type}-${result.id}')) {
          results.add(result);
        }
      }
    }

    addResults(firstPage.results);

    for (final response in rest) {
      if (response case Failure(:final exception)) {
        return Failure(exception);
      }

      addResults((response as Success<_SearchPage>).data.results);
    }

    return Success(results);
  }

  Future<Result<_SearchPage>> _fetchPage(
    String path, {
    required String? query,
    required int page,
    required String defaultType,
    Map<String, dynamic>? params,
    CancelToken? cancelToken,
  }) {
    return _api.get<_SearchPage>(
      path,
      query: {
        ...?params,
        'query': ?query,
        'page': page,
        'include_adult': false,
        'language': _tmdbLanguage(_languageCode()),
      },
      cancelToken: cancelToken,
      parser: (json) {
        final map = json as Map<String, dynamic>;
        final rawResults = map['results'] as List;

        return (
          results: [
            for (final raw in rawResults)
              SearchResult.fromJson(raw as Map<String, dynamic>, defaultType),
          ],
          totalPages: (map['total_pages'] as num?)?.toInt() ?? 1,
        );
      },
    );
  }

  @override
  Future<Result<List<String>>> genreNames(SearchType type) async {
    final loaded = await _genresService.ensureLoaded(
      languageCode: _languageCode(),
    );

    if (loaded case Failure(:final exception)) {
      return Failure(exception);
    }

    final types = switch (type) {
      SearchType.all => ['movie', 'tv'],
      SearchType.movies => ['movie'],
      SearchType.tv => ['tv'],
    };

    final names = <String>{};

    for (final currentType in types) {
      names.addAll(_genresService.forType(currentType).values);
    }

    return Success(names.toList()..sort());
  }
}
