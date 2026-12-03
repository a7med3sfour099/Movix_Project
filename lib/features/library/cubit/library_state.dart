import 'package:movixapp/features/home/data/media_item.dart';

class LibraryState {
  final List<MediaItem> favorites;
  final List<MediaItem> watchlist;

  final List<MediaItem> history;

  final int selectedTab;

  const LibraryState({
    this.favorites = const [],
    this.watchlist = const [],
    this.history = const [],
    this.selectedTab = 0,
  });

  LibraryState copyWith({
    List<MediaItem>? favorites,
    List<MediaItem>? watchlist,
    List<MediaItem>? history,
    int? selectedTab,
  }) {
    return LibraryState(
      favorites: favorites ?? this.favorites,
      watchlist: watchlist ?? this.watchlist,
      history: history ?? this.history,
      selectedTab: selectedTab ?? this.selectedTab,
    );
  }
}
