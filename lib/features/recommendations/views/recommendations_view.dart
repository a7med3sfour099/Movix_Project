import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:movixapp/core/bottom_bar.dart';
import 'package:movixapp/core/network/app_exception_localizer.dart';
import 'package:movixapp/features/auth/widgets/custom_auth_appbar.dart';
import 'package:movixapp/features/home/cubit/media_grid_state.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/home/widgets/media_card_grid.dart';
import 'package:movixapp/features/home/widgets/search_bar_field.dart';
import 'package:movixapp/features/recommendations/cubit/recommendation_cubit.dart';
import 'package:movixapp/features/recommendations/cubit/recommendation_state.dart';
import 'package:movixapp/features/recommendations/widgets/recommendation_grid_skeleton.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class Recommendationsview extends StatefulWidget {
  const Recommendationsview({super.key});

  @override
  State<Recommendationsview> createState() => _RecommendationsviewState();
}

class _RecommendationsviewState extends State<Recommendationsview> {
  final TextEditingController _searchController = TextEditingController();

  String _query = '';
  GridSort _sort = GridSort.original;

  String _sortLabel(AppLocalizations l10n, GridSort sort) {
    return switch (sort) {
      GridSort.original => l10n.defaultSort,
      GridSort.topRated => l10n.topRated,
      GridSort.newest => l10n.newest,
      GridSort.title => l10n.sortAZ,
    };
  }

  List<MediaItem> _getVisibleItems(List<MediaItem> items) {
    final query = _query.trim().toLowerCase();

    final filtered = query.isEmpty
        ? [...items]
        : items
              .where((item) => item.title.toLowerCase().contains(query))
              .toList();

    switch (_sort) {
      case GridSort.original:
        return filtered;

      case GridSort.topRated:
        double rating(MediaItem item) => double.tryParse(item.rating) ?? -1;

        return filtered..sort((a, b) => rating(b).compareTo(rating(a)));

      case GridSort.newest:
        return filtered..sort((a, b) => b.date.compareTo(a.date));

      case GridSort.title:
        return filtered..sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
    }
  }

  void _openSort(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;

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
                Text(
                  l10n.sortBy,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                for (final option in GridSort.values)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      _sortLabel(l10n, option),
                      style: TextStyle(color: colors.onSurface),
                    ),
                    trailing: _sort == option
                        ? Icon(Symbols.check, color: colors.primary)
                        : null,
                    onTap: () {
                      setState(() => _sort = option);
                      Navigator.pop(sheetContext);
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
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      bottomNavigationBar: const BottomBar(),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 8),
              child: CustomAppbar(title: l10n.recommendations, back: true),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 4),
              child: Row(
                children: [
                  Expanded(
                    child: CustomSearchBar(
                      controller: _searchController,
                      hint: l10n.searchIn(l10n.recommendations),
                      onChanged: (value) {
                        setState(() => _query = value);
                      },
                      onSubmitted: (value) {
                        setState(() => _query = value);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  _sortButton(context),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<RecommendationCubit, RecommendationState>(
                builder: (context, state) {
                  if (state.loading) {
                    return const RecommendationGridSkeleton();
                  }

                  if (state.error != null) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              AppExceptionLocalizer.getMessage(
                                l10n,
                                state.error!,
                              ),
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: colors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: () {
                                context.read<RecommendationCubit>().retry();
                              },
                              child: Text(l10n.tryAgain),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (state.recommendations.isEmpty) {
                    return Center(
                      child: Text(
                        l10n.noRecommendationsAvailableYet,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    );
                  }

                  final visibleItems = _getVisibleItems(state.recommendations);

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: MediaCardGrid(
                      items: visibleItems,
                      emptyMessage: l10n.nothingHereYet,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sortButton(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final highlighted = _sort != GridSort.original;

    return Tooltip(
      message: AppLocalizations.of(context)!.sortBy,
      child: InkWell(
        onTap: () => _openSort(context),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: highlighted ? colors.primary : colors.outlineVariant,
            ),
          ),
          child: Icon(Symbols.swap_vert, color: colors.primary),
        ),
      ),
    );
  }
}
