import 'package:movixapp/features/library/data/library_filter.dart';

class LibraryViewState {
  final LibraryTab selectedTab;
  final Map<LibraryTab, MediaFilter> filters;

  const LibraryViewState({required this.selectedTab, required this.filters});

  LibraryViewState copyWith({
    LibraryTab? selectedTab,
    Map<LibraryTab, MediaFilter>? filters,
  }) {
    return LibraryViewState(
      selectedTab: selectedTab ?? this.selectedTab,
      filters: filters ?? this.filters,
    );
  }
}
