import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/core/bottom_bar.dart';
import 'package:movixapp/core/data/media_repository.dart';
import 'package:movixapp/core/services/genres_service.dart';
import 'package:movixapp/features/auth/widgets/custom_auth_appbar.dart';
import 'package:movixapp/features/home/cubit/catalog_filter_cubit.dart';
import 'package:movixapp/features/home/cubit/catalog_filter_state.dart';
import 'package:movixapp/features/home/cubit/media_grid_cubit.dart';
import 'package:movixapp/features/home/cubit/media_grid_state.dart';
import 'package:movixapp/features/home/screens/media_grid_view.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class CatalogView extends StatelessWidget {
  final String title;
  final String type;

  final MediaRepository? repository;
  final GenresService? genresService;
  final PageFetcher? pageFetcher;
  final Widget? bottomNavigationBar;

  const CatalogView({
    super.key,
    required this.title,
    required this.type,
    this.repository,
    this.genresService,
    this.pageFetcher,
    this.bottomNavigationBar,
  });

  @override
  Widget build(BuildContext context) {
    final repo = repository ?? MediaRepository.instance;
    final genres = genresService ?? GenresService.instance;

    genres.ensureLoaded();

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => CatalogFilterCubit()),
        BlocProvider(
          create: (context) => MediaGridCubit(
            pageFetcher ??
                (page) {
                  final filter = context.read<CatalogFilterCubit>().state;
                  return repo.getPage(
                    '/discover/$type',
                    type,
                    page: page,
                    params: filter.toParams(isMovie: type == 'movie'),
                  );
                },
          )..load(),
        ),
      ],
      child: _CatalogView(
        title: title,
        type: type,
        genresService: genres,
        bottomNavigationBar: bottomNavigationBar,
      ),
    );
  }
}

class _CatalogView extends StatelessWidget {
  final String title;
  final String type;

  final GenresService genresService;
  final Widget? bottomNavigationBar;

  const _CatalogView({
    required this.title,
    required this.type,
    required this.genresService,
    this.bottomNavigationBar,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      bottomNavigationBar: bottomNavigationBar ?? const BottomBar(),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomAppbar(title: title, back: true),
            _filters(context),
            const SizedBox(height: 8),
            const Expanded(child: MediaGridView()),
          ],
        ),
      ),
    );
  }

  Widget _filters(BuildContext context) {
    return BlocBuilder<CatalogFilterCubit, CatalogFilterState>(
      builder: (context, filter) {
        return BlocBuilder<GenresService, GenresState>(
          bloc: genresService,
          builder: (context, allGenres) {
            final l10n = AppLocalizations.of(context)!;
            final typedGenres = genresService.forType(type);
            final picked = filter.genreIds;

            final genreLabel = picked.isEmpty
                ? l10n.allGenres
                : picked.length == 1
                ? typedGenres[picked.first] ?? l10n.genre
                : l10n.selectedGenresCount(picked.length);

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _chip(
                    context,
                    genreLabel,
                    selected: true,
                    onTap: () => _openGenreSheet(context, typedGenres),
                  ),
                  const SizedBox(width: 10),
                  _chip(
                    context,
                    l10n.sort,
                    icon: Symbols.tune,
                    selected: false,
                    highlighted: filter.sort != CatalogSort.popular,
                    onTap: () => _openSortSheet(context, filter.sort),
                  ),
                  const SizedBox(width: 10),
                  _chip(
                    context,
                    l10n.arabic,
                    selected: filter.arabicOnly,
                    highlighted: filter.arabicOnly,
                    onTap: () {
                      context.read<CatalogFilterCubit>().toggleArabic();
                      _reloadGrid(context);
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _chip(
    BuildContext context,
    String label, {
    required bool selected,
    required VoidCallback onTap,
    IconData? icon,
    bool highlighted = false,
  }) {
    final colors = Theme.of(context).colorScheme;

    final backgroundColor = selected
        ? colors.primary
        : colors.surfaceContainerHighest;

    final foregroundColor = selected
        ? colors.onPrimary
        : colors.onSurfaceVariant;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: highlighted ? colors.primary : colors.outlineVariant,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: foregroundColor),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                color: foregroundColor,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openGenreSheet(BuildContext context, Map<int, String> genres) {
    final filterCubit = context.read<CatalogFilterCubit>();
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return BlocProvider(
          create: (_) => _GenreDraftCubit(filterCubit.state.genreIds),
          child: BlocBuilder<_GenreDraftCubit, Set<int>>(
            builder: (draftContext, draft) {
              final draftCubit = draftContext.read<_GenreDraftCubit>();

              return SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sheetTitle(context, l10n.genres),
                      const SizedBox(height: 12),
                      Flexible(
                        child: SingleChildScrollView(
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _genreChoice(
                                context,
                                l10n.all,
                                selected: draft.isEmpty,
                                onTap: draftCubit.clear,
                              ),
                              for (final g in genres.entries)
                                _genreChoice(
                                  context,
                                  g.value,
                                  selected: draft.contains(g.key),
                                  onTap: () => draftCubit.toggle(g.key),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(sheetContext);
                            filterCubit.applyGenres(draft);
                            _reloadGrid(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colors.primary,
                            foregroundColor: colors.onPrimary,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            l10n.apply,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _genreChoice(
    BuildContext context,
    String name, {
    required bool selected,
    required VoidCallback onTap,
  }) {
    final colors = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? colors.primary : colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          name,
          style: TextStyle(
            color: selected ? colors.onPrimary : colors.onSurfaceVariant,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  void _openSortSheet(BuildContext context, CatalogSort current) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;

    final labels = {
      CatalogSort.popular: l10n.mostPopular,
      CatalogSort.topRated: l10n.topRated,
      CatalogSort.newest: l10n.newest,
    };

    final filterCubit = context.read<CatalogFilterCubit>();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sheetTitle(context, l10n.sortBy),
                const SizedBox(height: 8),
                for (final entry in labels.entries)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      entry.value,
                      style: TextStyle(color: colors.onSurface),
                    ),
                    trailing: current == entry.key
                        ? Icon(Symbols.check, color: colors.primary)
                        : null,
                    onTap: () {
                      Navigator.pop(sheetContext);
                      filterCubit.selectSort(entry.key);
                      _reloadGrid(context);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _reloadGrid(BuildContext context) {
    if (context.mounted) {
      final filter = context.read<CatalogFilterCubit>().state;
      final grid = context.read<MediaGridCubit>();

      grid.setSort(
        filter.sort == CatalogSort.topRated
            ? GridSort.topRated
            : GridSort.original,
      );

      grid.load();
    }
  }

  Widget _sheetTitle(BuildContext context, String text) {
    return Text(
      text,
      style: TextStyle(
        color: Theme.of(context).colorScheme.onSurface,
        fontSize: 16,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

// The genres picked in the sheet, before the user taps Apply.
class _GenreDraftCubit extends Cubit<Set<int>> {
  _GenreDraftCubit(Set<int> start) : super(Set<int>.of(start));

  void toggle(int id) {
    final next = Set<int>.of(state);
    if (!next.remove(id)) next.add(id);
    emit(next);
  }

  void clear() => emit(<int>{});
}
