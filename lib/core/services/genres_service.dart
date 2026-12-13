import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/core/constants/api_endpoints.dart';
import 'package:movixapp/core/network/api_service.dart';
import 'package:movixapp/core/network/result.dart';

typedef GenreMap = Map<int, String>;
typedef GenresState = Map<String, GenreMap>;

class GenresService extends Cubit<GenresState> {
  GenresService._({ApiService? api})
    : _api = api ?? ApiService.instance,
      super(const {});

  static final GenresService instance = GenresService._();

  factory GenresService.test({required ApiService api}) {
    return GenresService._(api: api);
  }

  final ApiService _api;

  final Map<String, GenresState> _cacheByLanguage = {};
  final Map<String, Future<Result<void>>> _loadingFutures = {};

  String _currentLanguageCode = 'en';

  Future<Result<void>> ensureLoaded({String? languageCode}) {
    final requestedLanguageCode = languageCode ?? _currentLanguageCode;
    _currentLanguageCode = requestedLanguageCode;

    // Use cached genres if already loaded for this language.
    final cached = _cacheByLanguage[requestedLanguageCode];

    if (cached != null) {
      if (state != cached) {
        emit(cached);
      }

      return Future.value(const Success(null));
    }

    // Avoid displaying genres from the previous language.
    if (state.isNotEmpty) {
      emit(const {});
    }

    // Reuse an ongoing request for the same language.
    final existingFuture = _loadingFutures[requestedLanguageCode];

    if (existingFuture != null) {
      return existingFuture;
    }

    final future = _loadGenres(requestedLanguageCode).whenComplete(() {
      _loadingFutures.remove(requestedLanguageCode);
    });

    _loadingFutures[requestedLanguageCode] = future;

    return future;
  }

  Future<Result<void>> _loadGenres(String languageCode) async {
    final language = _tmdbLanguage(languageCode);

    final movieResult = await _api.get<GenreMap>(
      ApiEndpoints.movieGenres,
      query: {'language': language},
      parser: _parse,
    );

    if (movieResult case Failure(:final exception)) {
      return Failure(exception);
    }

    final tvResult = await _api.get<GenreMap>(
      ApiEndpoints.tvGenres,
      query: {'language': language},
      parser: _parse,
    );

    if (tvResult case Failure(:final exception)) {
      return Failure(exception);
    }

    final movies = (movieResult as Success<GenreMap>).data;
    final tv = (tvResult as Success<GenreMap>).data;

    final genres = Map<String, GenreMap>.unmodifiable({
      'movie': Map<int, String>.unmodifiable(movies),
      'tv': Map<int, String>.unmodifiable(tv),
    });

    // Cache results independently for each language.
    _cacheByLanguage[languageCode] = genres;

    // Do not overwrite the current state if another language
    // was selected while this request was running.
    if (!isClosed && _currentLanguageCode == languageCode) {
      emit(genres);
    }

    return const Success(null);
  }

  String _tmdbLanguage(String languageCode) {
    return switch (languageCode) {
      'ar' => 'ar',
      _ => 'en-US',
    };
  }

  GenreMap _parse(dynamic json) => {
    for (final genre in (json as Map<String, dynamic>)['genres'] as List)
      genre['id'] as int: genre['name'] as String,
  };

  GenreMap forType(String type) {
    return state[type] ?? const {};
  }

  String? nameFor(String type, int? id) {
    if (id == null) return null;
    return state[type]?[id];
  }

  @visibleForTesting
  void setGenresForTesting({
    required GenreMap movies,
    required GenreMap tv,
    String languageCode = 'en',
  }) {
    _currentLanguageCode = languageCode;

    final genres = Map<String, GenreMap>.unmodifiable({
      'movie': Map<int, String>.unmodifiable(movies),
      'tv': Map<int, String>.unmodifiable(tv),
    });

    _cacheByLanguage[languageCode] = genres;
    emit(genres);
  }
}
