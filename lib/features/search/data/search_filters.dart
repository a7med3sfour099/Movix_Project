import 'package:movixapp/core/services/genres_service.dart';
import 'package:movixapp/features/search/data/search_result.dart';
import 'package:movixapp/l10n/app_localizations.dart';

enum SearchType { all, movies, tv }

enum SearchSort { popularity, rating, releaseDate, title }

extension SearchSortText on SearchSort {
  String label(AppLocalizations l10n) => switch (this) {
    SearchSort.popularity => l10n.sortPopularity,
    SearchSort.rating => l10n.sortRating,
    SearchSort.releaseDate => l10n.sortReleaseDate,
    SearchSort.title => l10n.sortTitle,
  };

  String hint(AppLocalizations l10n, bool ascending) => switch (this) {
    SearchSort.popularity =>
      ascending ? l10n.leastPopularFirst : l10n.mostPopularFirst,
    SearchSort.rating => ascending ? '0 → 10' : '10 → 0',
    SearchSort.releaseDate => ascending ? l10n.oldestFirst : l10n.newestFirst,
    SearchSort.title => ascending ? 'A → Z' : 'Z → A',
  };
}

const List<int?> searchDecades = [null, 2020, 2010, 2000, 1990, 1980];

String decadeLabel(int? decade, AppLocalizations l10n) {
  if (decade == null) return l10n.allTime;
  if (decade == 1980) return l10n.older;
  return l10n.decade(decade);
}

/// Turns a year into its decade (1980 = older than 1990).
int decadeOf(int year) {
  if (year >= 2020) return 2020;
  if (year >= 2010) return 2010;
  if (year >= 2000) return 2000;
  if (year >= 1990) return 1990;
  return 1980;
}

class SearchFilters {
  final SearchType type;

  /// Genre names (they come from the API), so movie and TV genres can be mixed.
  final Set<String> genres;
  final double minRating;
  final int? decade;

  /// The Arabic button: only Arabic movies and TV shows (no people).
  final bool arabicOnly;

  const SearchFilters({
    this.type = SearchType.all,
    this.genres = const {},
    this.minRating = 0,
    this.decade,
    this.arabicOnly = false,
  });

  SearchFilters copyWith({
    SearchType? type,
    Set<String>? genres,
    double? minRating,
    int? decade,
    bool clearDecade = false,
    bool? arabicOnly,
  }) {
    return SearchFilters(
      type: type ?? this.type,
      genres: genres ?? this.genres,
      minRating: minRating ?? this.minRating,
      decade: clearDecade ? null : (decade ?? this.decade),
      arabicOnly: arabicOnly ?? this.arabicOnly,
    );
  }

  int get activeCount =>
      (type != SearchType.all ? 1 : 0) +
      (genres.isNotEmpty ? 1 : 0) +
      (minRating > 0 ? 1 : 0) +
      (decade != null ? 1 : 0);

  /// Any filter at all, including the Arabic button.
  /// (activeCount is the number on the Filter button, so it leaves Arabic out.)
  bool get hasActive => activeCount > 0 || arabicOnly;

  bool matches(SearchResult r) {
    // Arabic button: Arabic movies and TV shows only. People have no language.
    if (arabicOnly && (r.isPerson || r.originalLanguage != 'ar')) return false;

    // People have no genre, rating or release date.
    if (r.isPerson) {
      return genres.isEmpty && minRating == 0 && decade == null;
    }

    if (genres.isNotEmpty) {
      final genreMap = GenresService.instance.forType(r.type);
      final names = r.genreIds.map((id) => genreMap[id]);

      if (!names.any(genres.contains)) return false;
    }

    if (minRating > 0 && r.rating < minRating) return false;

    if (decade != null) {
      final year = r.year;
      if (year == null || decadeOf(year) != decade) return false;
    }
    return true;
  }
}
