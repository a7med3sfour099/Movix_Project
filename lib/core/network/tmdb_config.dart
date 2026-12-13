class TmdbConfig {
  TmdbConfig._();

  static const String baseUrl = 'https://api.themoviedb.org/3/';
  static const String imageBaseUrl = 'https://image.tmdb.org/t/p';

  static String _language = 'en-US';

  static String get language => _language;

  static void updateLanguage(String languageCode) {
    _language = switch (languageCode) {
      'ar' => 'ar',
      _ => 'en-US',
    };
  }

  static String posterUrl(String? path, {String size = 'w500'}) {
    final imagePath = path?.trim();

    if (imagePath == null || imagePath.isEmpty) return '';

    final normalizedPath = imagePath.startsWith('/')
        ? imagePath
        : '/$imagePath';

    return '$imageBaseUrl/$size$normalizedPath';
  }
}
