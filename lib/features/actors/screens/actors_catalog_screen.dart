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

/// Actors page with gender and sorting filters.
class ActorsCatalogScreen extends StatelessWidget {
  final String title;
  final ActorSort initialSort;

  const ActorsCatalogScreen({
    super.key,
    this.title = 'Actors',
    this.initialSort = ActorSort.popular,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ActorsFiltersCubit(initialSort)),
        BlocProvider(
          create: (context) {
            final filters = context.read<ActorsFiltersCubit>();
            return ActorsCubit(
              (page) => ActorsRepository().getPage(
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
  final String title;

  const _CatalogBody({required this.title});
  static const _genderLabels = {
    ActorGender.all: 'All Actors',
    ActorGender.female: 'Actresses',
    ActorGender.male: 'Actors (Male)',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppbar(
  title: title,
  back: true,
),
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
                        label: _genderLabels[filters.gender]!,
                        selected: true,
                        onTap: () => _openGenderSheet(context),
                      ),
                      const SizedBox(width: 10),
                      ActorsFilterChip(
                        label: filters.sort == ActorSort.popular
                            ? 'Filter'
                            : filters.sort.label,
                        icon: Symbols.tune,
                        highlighted: filters.sort != ActorSort.popular,
                        onTap: () => _openSortSheet(context),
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

  void _openGenderSheet(BuildContext context) {
    final filters = context.read<ActorsFiltersCubit>().state;
    showFilterSheet(
      context: context,
      title: 'Show',
      options: _genderLabels,
      selected: filters.gender,
      onSelected: (g) => context.read<ActorsFiltersCubit>().setGender(g),
    );
  }

  void _openSortSheet(BuildContext context) {
    final filters = context.read<ActorsFiltersCubit>().state;
    showFilterSheet(
      context: context,
      title: 'Sort by',
      options: {for (final s in ActorSort.values) s: s.label},
      selected: filters.sort,
      onSelected: (s) => context.read<ActorsFiltersCubit>().setSort(s),
    );
  }
}
