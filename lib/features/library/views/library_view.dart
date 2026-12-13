import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/Widgets/custom_snackbar.dart';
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
import 'package:movixapp/l10n/app_localizations.dart';

class LibraryView extends StatelessWidget {
  final LibraryTab? initialTab;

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

  String _tabLabel(LibraryTab tab, AppLocalizations l10n) {
    return switch (tab) {
      LibraryTab.favorites => l10n.favorites,
      LibraryTab.watchlist => l10n.watchlist,
      LibraryTab.history => l10n.history,
    };
  }

  String _filterLabel(MediaFilter filter, AppLocalizations l10n) {
    return switch (filter) {
      MediaFilter.all => l10n.all,
      MediaFilter.movies => l10n.movies,
      MediaFilter.tv => l10n.tvShows,
    };
  }

  MediaFilter _filterOf(LibraryViewState state, LibraryTab tab) =>
      state.filters[tab] ?? MediaFilter.all;

  List<MediaItem> _itemsFor(
    LibraryState state,
    LibraryViewState viewState,
    LibraryTab tab,
  ) {
    final all = switch (tab) {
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
    showCustomSnackBar(context, message: message);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
                            Text(
                              l10n.library,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),

                      UnderlineTabs(
                        tabs: [for (final tab in _tabs) _tabLabel(tab, l10n)],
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

  Widget _filterBar(
    BuildContext context,
    LibraryViewState state,
    LibraryTab tab,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: HomeTabs(
          tabs: [
            for (final filter in MediaFilter.values)
              _filterLabel(filter, AppLocalizations.of(context)!),
          ],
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
                child: _emptyState(context, viewState, tab),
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
    final l10n = AppLocalizations.of(context)!;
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
            _snack(context, l10n.removedFromFavorites);
          } else {
            cubit.addToFavorites(item);
            _snack(context, l10n.addedToFavorites);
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
          _snack(context, l10n.removedFromHistory);
        } else {
          cubit.markWatched(item);
          _snack(context, l10n.addedToHistory);
        }
      },
      onToggleWatchlist: () {
        if (cubit.isWatched(item.id, item.type)) {
          _snack(context, l10n.alreadyWatchedCannotAddToWatchlist);
        } else if (cubit.isInWatchlist(item.id, item.type)) {
          cubit.removeFromWatchlist(item);
          _snack(context, l10n.removedFromWatchlist);
        } else {
          cubit.addFavoriteToWatchlist(item);
          _snack(context, l10n.addedToWatchlist);
        }
      },
    );
  }

  Widget _emptyState(
    BuildContext context,
    LibraryViewState state,
    LibraryTab tab,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final (icon, title, subtitle) = switch (tab) {
      LibraryTab.favorites => (
        Symbols.favorite,
        l10n.noFavoritesYet,
        l10n.savedMoviesAndShowsAppearHere,
      ),
      LibraryTab.watchlist => (
        Symbols.bookmark,
        l10n.yourWatchlistIsEmpty,
        l10n.savedMoviesAndShowsAppearHere,
      ),
      LibraryTab.history => (
        Symbols.history,
        l10n.noHistoryYet,
        l10n.watchedMoviesAndShowsAppearHere,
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
            filtered
                ? l10n.nothingForFilter(_filterLabel(filter, l10n))
                : subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.tertiary, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
