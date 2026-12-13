import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/core/bottom_bar.dart';
import 'package:movixapp/core/data/media_repository.dart';
import 'package:movixapp/features/auth/widgets/custom_auth_appbar.dart';
import 'package:movixapp/features/home/cubit/media_grid_cubit.dart';
import 'package:movixapp/features/home/cubit/media_grid_state.dart';
import 'package:movixapp/features/home/widgets/search_bar_field.dart';
import 'package:movixapp/features/home/screens/media_grid_view.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/l10n/app_localizations.dart';

/// Used for: Popular Movies, Popular TV Shows, Top Movies, Top TV Shows,
/// Trending, Discover, Now Playing ("See More" from the home sections).
/// Has a search bar (by title) and a Sort button that work on the list.
class MediaListScreen extends StatelessWidget {
  final String title;
  final String path;
  final String type;
  final Map<String, dynamic>? params;

  /// Shows the "COMING SOON" overlay on every card and only upcoming movies.
  final bool upcoming;

  const MediaListScreen({
    super.key,
    required this.title,
    required this.path,
    this.type = 'movie',
    this.params,
    this.upcoming = false,
  });

  String sortLabel(AppLocalizations l10n, GridSort sort) {
    return switch (sort) {
      GridSort.original => l10n.defaultSort,
      GridSort.topRated => l10n.topRated,
      GridSort.newest => l10n.newest,
      GridSort.title => l10n.sortAZ,
    };
  }

  void _openSort(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<MediaGridCubit>();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.quaternary,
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
                Text(
                  l10n.sortBy,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                for (final option in GridSort.values)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      sortLabel(l10n, option),
                      style: const TextStyle(color: Colors.white),
                    ),
                    trailing: cubit.sort == option
                        ? const Icon(Symbols.check, color: AppColors.primary)
                        : null,
                    onTap: () {
                      Navigator.pop(sheetContext);
                      cubit.setSort(option);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = MediaRepository.instance;
    final l10n = AppLocalizations.of(context)!;
    return BlocProvider(
      create: (_) => MediaGridCubit(
        (page) => upcoming
            ? repo.getUpcomingPage(page)
            : repo.getPage(path, type, page: page, params: params),
      )..load(),
      child: Builder(
        builder: (context) => Scaffold(
          backgroundColor: AppColors.darkSurface,
          bottomNavigationBar: const BottomBar(),
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 8),
                  child: CustomAppbar(title: title, back: true),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: CustomSearchBar(
                          controller: context
                              .read<MediaGridCubit>()
                              .searchController,
                          hint: l10n.searchIn(title),
                          onChanged: (text) =>
                              context.read<MediaGridCubit>().debounceQuery(
                                text,
                                text.trim().isEmpty
                                    ? Duration.zero
                                    : searchDelay,
                              ),
                          onSubmitted: (text) =>
                              context.read<MediaGridCubit>().submitQuery(text),
                        ),
                      ),
                      const SizedBox(width: 10),
                      BlocBuilder<MediaGridCubit, MediaGridState>(
                        builder: (context, _) => _sortButton(
                          context,
                          highlighted:
                              context.read<MediaGridCubit>().sort !=
                              GridSort.original,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(child: MediaGridView(upcoming: upcoming)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sortButton(BuildContext context, {required bool highlighted}) {
    return Tooltip(
      message: AppLocalizations.of(context)!.sortBy,
      child: InkWell(
        onTap: () => _openSort(context),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.quaternary,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: highlighted ? AppColors.primary : AppColors.subtleBorder,
            ),
          ),
          child: const Icon(Symbols.swap_vert, color: AppColors.primary),
        ),
      ),
    );
  }
}
