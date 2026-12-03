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
  factory GenresService.test({required ApiService api}) =>
    GenresService._(api: api);
  final ApiService _api;

  final Map<String, GenreMap> _byType = {};
  bool _loaded = false;
  Future<Result<void>>? _loadingFuture;

  Future<Result<void>> ensureLoaded() {
    if (_loaded) {
      return Future.value(const Success(null));
    }

    return _loadingFuture ??= _loadGenres().whenComplete(() {
      _loadingFuture = null;
    });
  }

  Future<Result<void>> _loadGenres() async {
    final movieResult = await _api.get<GenreMap>(
      ApiEndpoints.movieGenres,
      parser: _parse,
    );

    if (movieResult case Failure(:final exception)) {
      return Failure(exception);
    }

    final tvResult = await _api.get<GenreMap>(
      ApiEndpoints.tvGenres,
      parser: _parse,
    );

    if (tvResult case Failure(:final exception)) {
      return Failure(exception);
    }

    final movies = (movieResult as Success<GenreMap>).data;
    final tv = (tvResult as Success<GenreMap>).data;

    _byType
      ..['movie'] = Map.unmodifiable(movies)
      ..['tv'] = Map.unmodifiable(tv);

    _loaded = true;

    emit(Map.unmodifiable({'movie': _byType['movie']!, 'tv': _byType['tv']!}));

    return const Success(null);
  }

  GenreMap _parse(dynamic json) => {
    for (final genre in (json as Map<String, dynamic>)['genres'] as List)
      genre['id'] as int: genre['name'] as String,
  };

  GenreMap forType(String type) {
    return _byType[type] ?? const {};
  }
  @visibleForTesting
void setGenresForTesting({
  required GenreMap movies,
  required GenreMap tv,
}) {
  _byType
    ..['movie'] = Map.unmodifiable(movies)
    ..['tv'] = Map.unmodifiable(tv);

  _loaded = true;
}

  String? nameFor(String type, int? id) {
    if (id == null) return null;
    return _byType[type]?[id];
  }
}
