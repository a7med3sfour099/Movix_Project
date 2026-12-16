import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/core/bottom_bar.dart';
import 'package:movixapp/core/localization/locale_cubit.dart';
import 'package:movixapp/core/network/app_exception_localizer.dart';
import 'package:movixapp/features/auth/widgets/custom_auth_appbar.dart';
import 'package:movixapp/features/home/widgets/search_bar_field.dart';
import 'package:movixapp/features/search/cubit/history_cubit.dart';
import 'package:movixapp/features/search/cubit/search_cubit.dart';
import 'package:movixapp/features/search/data/search_api.dart';
import 'package:movixapp/features/search/data/search_filters.dart';
import 'package:movixapp/features/search/data/search_history_database.dart';
import 'package:movixapp/features/search/data/search_result.dart';
import 'package:movixapp/features/search/widgets/search_result_tile.dart';
import 'package:movixapp/features/search/widgets/search_sheets.dart';
import 'package:movixapp/features/search/widgets/search_skeleton.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class SearchScreen extends StatelessWidget {
  final String initialQuery;
  final SearchApiDataSource? searchApi;
  final SearchHistoryDataSource? historyDatabase;
  final Widget? bottomNavigationBar;

  const SearchScreen({
    super.key,
    this.initialQuery = '',
    this.searchApi,
    this.historyDatabase,
    this.bottomNavigationBar,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => SearchCubit(
            api: searchApi,
            initialQuery: initialQuery,
            languageCode: () => context.read<LocaleCubit>().state.languageCode,
          )..initialize(initialQuery),
        ),
        BlocProvider(create: (_) => HistoryCubit(db: historyDatabase)),
      ],
      child: Builder(builder: (context) => _buildSearchScreen(context)),
    );
  }

  Widget _buildSearchScreen(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: CustomAppbar(title: l10n.search),
      backgroundColor: colorScheme.surface,
      bottomNavigationBar: bottomNavigationBar ?? const BottomBar(),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: CustomSearchBar(
                controller: context.read<SearchCubit>().searchController,
                hint: l10n.searchMoviesTvActorsHint,
                onChanged: (text) => _onChanged(context, text),
                onSubmitted: (text) => _onSubmitted(context, text),
              ),
            ),
            BlocBuilder<SearchCubit, SearchState>(
              builder: (context, state) => _chips(context, state),
            ),
            Expanded(
              child: BlocBuilder<SearchCubit, SearchState>(
                builder: (context, state) => _body(context, state),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onChanged(BuildContext context, String text) {
    context.read<SearchCubit>().debounceSearch(
      text,
      text.trim().isEmpty ? Duration.zero : searchDelay,
    );
  }

  void _onSubmitted(BuildContext context, String text) {
    context.read<SearchCubit>().submitSearch(text);
    context.read<HistoryCubit>().addSearch(text);
  }

  void _useSearch(BuildContext context, String text) {
    context.read<SearchCubit>().useSearch(text);
  }

  void _onOpened(BuildContext context, SearchResult result) {
    final search = context.read<SearchCubit>();
    final history = context.read<HistoryCubit>();
    history.addSearch(search.state.query);
    history.addViewed(result);
  }

  Future<void> _openFilters(BuildContext context, SearchState state) async {
    final result = await showFilterSheet(
      context,
      current: state.filters,
      api: context.read<SearchCubit>().searchApi,
    );

    if (result != null && context.mounted) {
      context.read<SearchCubit>().applyFilters(result);
    }
  }

  Future<void> _openSort(BuildContext context, SearchState state) async {
    final choice = await showSortSheet(
      context,
      sort: state.sort,
      ascending: state.ascending,
    );
    if (choice != null && context.mounted) {
      context.read<SearchCubit>().applySort(choice.sort, choice.ascending);
    }
  }

  Widget _chips(BuildContext context, SearchState state) {
    final l10n = AppLocalizations.of(context)!;
    final active = state.filters.activeCount;

    final sortText =
        '${l10n.sort}: ${state.sort.label(l10n)} '
        '(${state.ascending ? l10n.ascending : l10n.descending})';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Wrap(
        spacing: 10,
        runSpacing: 8,
        children: [
          _chip(
            context,
            icon: Symbols.tune,
            label: active == 0 ? l10n.filter : l10n.filterWithCount(active),
            highlighted: active > 0,
            onTap: () => _openFilters(context, state),
          ),
          _chip(
            context,
            icon: Symbols.swap_vert,
            label: sortText,
            highlighted: state.sort != SearchSort.popularity || state.ascending,
            onTap: () => _openSort(context, state),
          ),
          _chip(
            context,
            icon: Symbols.translate,
            label: l10n.arabicOnly,
            highlighted: state.filters.arabicOnly,
            selected: state.filters.arabicOnly,
            onTap: () => context.read<SearchCubit>().toggleArabic(),
          ),
        ],
      ),
    );
  }

  Widget _chip(
    BuildContext context, {
    required IconData icon,
    required String label,
    required bool highlighted,
    required VoidCallback onTap,
    bool selected = false,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? colorScheme.primary
              : colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: highlighted
                ? colorScheme.primary
                : colorScheme.outlineVariant,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? colorScheme.onPrimary : colorScheme.primary,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected
                      ? colorScheme.onPrimary
                      : colorScheme.onSurface,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _message(BuildContext context, IconData icon, String text) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 44, color: colorScheme.onSurfaceVariant),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _historyView(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<HistoryCubit, HistoryState>(
      builder: (context, history) {
        if (history.searches.isEmpty && history.viewed.isEmpty) {
          return _message(context, Symbols.search, l10n.searchEmptyHint);
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            if (history.searches.isNotEmpty) ...[
              _historyTitle(
                context,
                l10n.searchHistory,
                context.read<HistoryCubit>().clearSearches,
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: history.searches.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) =>
                      _historyChip(context, history.searches[index]),
                ),
              ),
              const SizedBox(height: 20),
            ],
            if (history.viewed.isNotEmpty) ...[
              _historyTitle(
                context,
                l10n.recentlyViewed,
                context.read<HistoryCubit>().clearViewed,
              ),
              const SizedBox(height: 10),
              for (final item in history.viewed) ...[
                SearchResultTile(
                  result: item,
                  onOpen: () => context.read<HistoryCubit>().addViewed(item),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ],
        );
      },
    );
  }

  Widget _historyTitle(
    BuildContext context,
    String text,
    VoidCallback onClear,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        InkWell(
          onTap: onClear,
          customBorder: const CircleBorder(),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Icon(
              Symbols.delete,
              color: colorScheme.onSurfaceVariant,
              size: 22,
            ),
          ),
        ),
      ],
    );
  }

  Widget _historyChip(BuildContext context, String text) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: () => _useSearch(context, text),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: TextStyle(color: colorScheme.onSurface, fontSize: 13),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, SearchState state) {
    if (state.query.isEmpty && !state.browsing) {
      return _historyView(context);
    }

    if (state.loading) {
      return const SearchSkeleton();
    }

    if (state.error != null) {
      final colorScheme = Theme.of(context).colorScheme;

      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppExceptionLocalizer.getMessage(
                AppLocalizations.of(context)!,
                state.error!,
              ),
              style: TextStyle(color: colorScheme.onSurface),
            ),
            TextButton(
              onPressed: context.read<SearchCubit>().retry,
              child: Text(AppLocalizations.of(context)!.tryAgain),
            ),
          ],
        ),
      );
    }

    final items = state.visible;

    if (items.isEmpty) {
      return _message(
        context,
        Symbols.search_off,
        state.results.isEmpty
            ? AppLocalizations.of(context)!.noSearchResults
            : AppLocalizations.of(context)!.noResultsMatchFilters,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) => SearchResultTile(
        result: items[index],
        onOpen: () => _onOpened(context, items[index]),
      ),
    );
  }
}
