import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/core/bottom_bar.dart';
import 'package:movixapp/features/actors/cubit/actors_cubit.dart';
import 'package:movixapp/features/actors/cubit/actors_filter_cubit.dart';
import 'package:movixapp/features/actors/data/actor.dart';
import 'package:movixapp/features/actors/data/actor_sort.dart';
import 'package:movixapp/features/actors/data/actors_repository.dart';
import 'package:movixapp/features/actors/widgets/actors_grid_view.dart';
import 'package:movixapp/features/auth/widgets/custom_auth_appbar.dart';
import 'package:movixapp/features/actors/widgets/filter_chip.dart';
import 'package:movixapp/features/actors/widgets/filter_sheet.dart';
import 'package:movixapp/l10n/app_localizations.dart';

/// Actors page with gender and sorting filters.
class ActorsCatalogScreen extends StatelessWidget {
  final String? title;
  final ActorSort initialSort;
  final ActorsRepository? repository;

  const ActorsCatalogScreen({
    super.key,
    this.title,
    this.initialSort = ActorSort.popular,
    this.repository,
  });

  @override
  Widget build(BuildContext context) {
    final actorsRepository = repository ?? ActorsRepository();

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ActorsFiltersCubit(initialSort)),
        BlocProvider(
          create: (context) {
            final filters = context.read<ActorsFiltersCubit>();
            return ActorsCubit(
              (page) => actorsRepository.getPage(
                filters.state.sort.path,
                page: page,
                gender: filters.state.gender,
              ),
            )..load();
          },
        ),
      ],
      child: BlocListener<ActorsFiltersCubit, ActorsFiltersState>(
        listenWhen: (prev, next) => prev != next,
        listener: (context, _) => context.read<ActorsCubit>().load(),
        child: _CatalogBody(title: title),
      ),
    );
  }
}

class _CatalogBody extends StatelessWidget {
  final String? title;

  const _CatalogBody({required this.title});
  String _genderLabel(AppLocalizations l10n, ActorGender gender) {
    return switch (gender) {
      ActorGender.all => l10n.allActors,
      ActorGender.female => l10n.actresses,
      ActorGender.male => l10n.maleActors,
    };
  }

  String _sortLabel(AppLocalizations l10n, ActorSort sort) {
    return switch (sort) {
      ActorSort.popular => l10n.mostPopular,
      ActorSort.trendingDay => l10n.trendingToday,
      ActorSort.trendingWeek => l10n.trendingThisWeek,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: CustomAppbar(title: title ?? l10n.actors, back: true),
      bottomNavigationBar: const BottomBar(),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: BlocBuilder<ActorsFiltersCubit, ActorsFiltersState>(
                builder: (context, filters) {
                  return Row(
                    children: [
                      ActorsFilterChip(
                        label: _genderLabel(l10n, filters.gender),
                        selected: true,
                        onTap: () => _openGenderSheet(context, l10n, filters),
                      ),
                      const SizedBox(width: 10),
                      ActorsFilterChip(
                        label: filters.sort == ActorSort.popular
                            ? l10n.filter
                            : _sortLabel(l10n, filters.sort),
                        icon: Symbols.tune,
                        highlighted: filters.sort != ActorSort.popular,
                        onTap: () => _openSortSheet(context, l10n, filters),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            const Expanded(child: ActorsGridView()),
          ],
        ),
      ),
    );
  }

  void _openGenderSheet(
    BuildContext context,
    AppLocalizations l10n,
    ActorsFiltersState filters,
  ) {
    showFilterSheet(
      context: context,
      title: l10n.show,
      options: {
        ActorGender.all: l10n.allActors,
        ActorGender.female: l10n.actresses,
        ActorGender.male: l10n.maleActors,
      },
      selected: filters.gender,
      onSelected: (gender) =>
          context.read<ActorsFiltersCubit>().setGender(gender),
    );
  }

  void _openSortSheet(
    BuildContext context,
    AppLocalizations l10n,
    ActorsFiltersState filters,
  ) {
    showFilterSheet(
      context: context,
      title: l10n.sortBy,
      options: {
        for (final sort in ActorSort.values) sort: _sortLabel(l10n, sort),
      },
      selected: filters.sort,
      onSelected: (sort) => context.read<ActorsFiltersCubit>().setSort(sort),
    );
  }
}
