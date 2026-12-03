import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/Widgets/underline_tabs.dart';
import 'package:movixapp/core/bottom_bar.dart';
import 'package:movixapp/features/details/views/media_details_view.dart';
import 'package:movixapp/features/library/widgets/history_card_widget.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/home/widgets/home_tabs.dart';
import 'package:movixapp/features/library/cubit/library_cubit.dart';
import 'package:movixapp/features/library/cubit/library_state.dart';
import 'package:movixapp/features/library/cubit/library_view_cubit.dart';
import 'package:movixapp/features/library/cubit/library_view_state.dart';
import 'package:movixapp/features/library/data/library_filter.dart';
import 'package:movixapp/features/library/widgets/library_card_widget.dart';
import 'package:movixapp/core/constants/app_colors.dart';

class LibraryView extends StatelessWidget {
  /// Which tab to open first (e.g. from a Profile card).
  /// null = open the tab that was selected last time.
  final LibraryTab? initialTab;

  /// Which Movies / TV filter to start with.
  final MediaFilter initialFilter;

  const LibraryView({
    super.key,
    this.initialTab,
    this.initialFilter = MediaFilter.all,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LibraryViewCubit(
        library: context.read<LibraryCubit>(),
        initialTab: initialTab,
        initialFilter: initialFilter,
      ),
      child: const _LibraryViewBody(),
    );
  }
}

class _LibraryViewBody extends StatelessWidget {
  const _LibraryViewBody();

  static const _tabs = LibraryTab.values;

  MediaFilter _filterOf(LibraryViewState state, LibraryTab tab) =>
      state.filters[tab] ?? MediaFilter.all;

  List<MediaItem> _itemsFor(
    LibraryState state,
    LibraryViewState viewState,
    LibraryTab tab,
  ) {
    final all = switch (tab) {
      // Newest added first
      LibraryTab.favorites => state.favorites.reversed,
      LibraryTab.watchlist => state.watchlist.reversed,
      LibraryTab.history => state.history,
    };
    return all.where(_filterOf(viewState, tab).matches).toList();
  }

  void _openDetails(BuildContext context, MediaItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MediaDetailsView(id: item.id, type: item.type),
      ),
    );
  }

  void _remove(BuildContext context, MediaItem item, LibraryTab tab) {
    final cubit = context.read<LibraryCubit>();
    switch (tab) {
      case LibraryTab.favorites:
        cubit.removeFromFavorites(item);
      case LibraryTab.watchlist:
        cubit.removeFromWatchlist(item);
      case LibraryTab.history:
        cubit.removeFromHistory(item);
    }
  }

  void _snack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkSurface,
      bottomNavigationBar: const BottomBar(),
      body: SafeArea(
        child: BlocBuilder<LibraryCubit, LibraryState>(
          builder: (context, libraryState) =>
              BlocBuilder<LibraryViewCubit, LibraryViewState>(
                builder: (context, viewState) {
                  return Column(
                    children: [
                      // Header
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            const Text(
                              'Library',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Tabs: Favorites | Watchlist | History
                      UnderlineTabs(
                        tabs: const ['Favorites', 'Watchlist', 'History'],
                        counts: [
                          libraryState.favorites.length,
                          libraryState.watchlist.length,
                          libraryState.history.length,
                        ],
                        selectedIndex: _tabs.indexOf(viewState.selectedTab),
                        onTap: (index) => context
                            .read<LibraryViewCubit>()
                            .goToTab(_tabs[index]),
                      ),
                      // Swipe left / right to move between the 3 pages.
                      Expanded(
                        child: PageView(
                          controller: context
                              .read<LibraryViewCubit>()
                              .pageController,
                          onPageChanged: context
                              .read<LibraryViewCubit>()
                              .pageChanged,
                          children: [
                            for (final tab in _tabs)
                              _page(context, libraryState, viewState, tab),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
        ),
      ),
    );
  }

  /// Filter chips (All / Movies / TV Shows). They live INSIDE each page's
  /// scroll view, so they scroll away with the content.
  Widget _filterBar(
    BuildContext context,
    LibraryViewState state,
    LibraryTab tab,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: HomeTabs(
          tabs: [for (final f in MediaFilter.values) f.label],
          selectedIndex: MediaFilter.values.indexOf(_filterOf(state, tab)),
          onTap: (index) => context.read<LibraryViewCubit>().setFilter(
            tab,
            MediaFilter.values[index],
          ),
        ),
      ),
    );
  }

  Widget _page(
    BuildContext context,
    LibraryState libraryState,
    LibraryViewState viewState,
    LibraryTab tab,
  ) {
    final items = _itemsFor(libraryState, viewState, tab);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isHistory = tab == LibraryTab.history;
        final width = constraints.maxWidth;
        const horizontalPadding = 16.0;

        // History keeps the card from the Figma design.
        final double gap = isHistory ? 18 : 12;
        final columns = !isHistory
            ? 2
            : width < 600
            ? 2
            : width < 900
            ? 3
            : 4;
        final cellWidth =
            (width - horizontalPadding * 2 - gap * (columns - 1)) / columns;
        final extent = cellWidth * 1.5 + (isHistory ? 130 : 135);

        return CustomScrollView(
          key: PageStorageKey<String>('library_scroll_${tab.name}'),
          slivers: [
            SliverToBoxAdapter(child: _filterBar(context, viewState, tab)),
            if (items.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _emptyState(viewState, tab),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: gap,
                    mainAxisSpacing: isHistory ? 18 : 16,
                    mainAxisExtent: extent,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _card(context, items[index], tab),
                    childCount: items.length,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _card(BuildContext context, MediaItem item, LibraryTab tab) {
    final cubit = context.read<LibraryCubit>();

    if (tab == LibraryTab.history) {
      return HistoryCard(
        item: item,
        isFavorite: cubit.isFavorite(item.id, item.type),
        onTap: () => _openDetails(context, item),
        onDelete: () => cubit.removeFromHistory(item),
        // add to Favorites, or remove it if it is already there
        onFavorite: () {
          if (cubit.isFavorite(item.id, item.type)) {
            cubit.toggleFavorite(item);
            _snack(context, 'Removed from favorites');
          } else {
            cubit.addToFavorites(item);
            _snack(context, 'Added to favorites');
          }
        },
      );
    }

    return LibraryCard(
      item: item,
      isFavoriteTab: tab == LibraryTab.favorites,
      isWatched: cubit.isWatched(item.id, item.type),
      isInWatchlist: cubit.isInWatchlist(item.id, item.type),
      onTap: () => _openDetails(context, item),
      onDelete: () => _remove(context, item, tab),
      // add to History, or remove it if it is already there
      onToggleHistory: () {
        if (cubit.isWatched(item.id, item.type)) {
          cubit.removeFromHistory(item);
          _snack(context, 'Removed from history');
        } else {
          cubit.markWatched(item);
          _snack(context, 'Added to history');
        }
      },
      // add to Watchlist, or remove it if it is already there
      onToggleWatchlist: () {
        if (cubit.isWatched(item.id, item.type)) {
          _snack(context, 'Already watched, so it can\'t go to the watchlist');
        } else if (cubit.isInWatchlist(item.id, item.type)) {
          cubit.removeFromWatchlist(item);
          _snack(context, 'Removed from watchlist');
        } else {
          cubit.addFavoriteToWatchlist(item);
          _snack(context, 'Added to watchlist');
        }
      },
    );
  }

  Widget _emptyState(LibraryViewState state, LibraryTab tab) {
    final (icon, title, subtitle) = switch (tab) {
      LibraryTab.favorites => (
        Symbols.favorite,
        'No favorites yet',
        'Saved movies and shows will show up here',
      ),
      LibraryTab.watchlist => (
        Symbols.bookmark,
        'Your watchlist is empty',
        'Saved movies and shows will show up here',
      ),
      LibraryTab.history => (
        Symbols.history,
        'No History Yet',
        'Movies and shows you mark as watched will show up here',
      ),
    };
    final filter = _filterOf(state, tab);
    final filtered = filter != MediaFilter.all;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: AppColors.primary),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            filtered ? 'Nothing here for "${filter.label}"' : subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.tertiary, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
