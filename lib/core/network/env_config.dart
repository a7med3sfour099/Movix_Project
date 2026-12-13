import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

class EnvConfig {
  EnvConfig._();

  static const String _dartDefineToken = String.fromEnvironment(
    'TMDB_ACCESS_TOKEN',
  );

  static const String _assetPath = 'env.json';

  static Map<String, dynamic>? _cache;
  static Future<void>? _initFuture;

  static Future<void> init() {
    return _initFuture ??= _load();
  }

  static Future<void> _load() async {
    try {
      final raw = await rootBundle.loadString(_assetPath);
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        _cache = decoded;
      } else {
        _cache = const {};
      }
    } catch (_) {
      _cache = const {};
    }
  }

  static String get tmdbAccessToken {
    final dartDefineToken = _dartDefineToken.trim();
    if (dartDefineToken.isNotEmpty) return dartDefineToken;
    final fromJson = _cache?['TMDB_ACCESS_TOKEN'];
    if (fromJson is String && fromJson.trim().isNotEmpty) return fromJson.trim();
    throw StateError(
      'TMDB_ACCESS_TOKEN is missing. '
      'Add it to env.json or provide it using '
      '--dart-define=TMDB_ACCESS_TOKEN=YOUR_TOKEN.',
    );
  }
}
