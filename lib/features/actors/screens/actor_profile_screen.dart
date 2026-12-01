import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/Widgets/details_scaffold.dart';
import 'package:movixapp/Widgets/underline_tabs.dart';
import 'package:movixapp/core/utils/date_utils.dart';
import 'package:movixapp/features/actors/cubit/person_cubit.dart';
import 'package:movixapp/features/actors/cubit/profile_tab_cubit.dart';
import 'package:movixapp/features/actors/data/person_details.dart';
import 'package:movixapp/features/actors/widgets/actor_about_tab.dart';
import 'package:movixapp/features/actors/widgets/actor_hero.dart';
import 'package:movixapp/features/actors/widgets/actor_profile_skeleton.dart';
import 'package:movixapp/features/actors/widgets/stat_boxes.dart';
import 'package:movixapp/features/movies/widgets/media_card_grid.dart';

class ActorProfileScreen extends StatelessWidget {
  final int id;

  const ActorProfileScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => PersonCubit(id)..load()),
        BlocProvider(create: (_) => ProfileTabCubit()),
      ],
      child: BlocBuilder<PersonCubit, PersonState>(
        builder: (context, state) {
          final person = state.person;
          return DetailsScaffold(
            title: 'Actor Profile',
            loading: state.loading,
            loadingBody: const ActorProfileSkeleton(),
            error: state.error,
            onRetry: () => context.read<PersonCubit>().load(),
            body: person == null ? null : _ProfileBody(person: person),
          );
        },
      ),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  final PersonDetails person;
  const _ProfileBody({required this.person});

  @override
  Widget build(BuildContext context) {
    final age = ageFrom(person.birthday, deathday: person.deathday);

    return BlocBuilder<ProfileTabCubit, int>(
      builder: (context, tab) {
        return ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            ActorHero(person: person),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: StatBoxes(
                stats: [
                  (
                    person.deathday == null ? 'Age' : 'Age at death',
                    age == null ? '' : '$age Years',
                  ),
                  ('Born', formatDate(person.birthday)),
                  ('Birthplace', person.birthplace),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: UnderlineTabs(
                tabs: const ['About', 'Movies', 'TV Shows'],
                counts: [null, person.movies.length, person.tvShows.length],
                selectedIndex: tab,
                onTap: (i) => context.read<ProfileTabCubit>().select(i),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: switch (tab) {
                1 => MediaCardGrid(
                  items: person.movies,
                  emptyMessage: 'No movies found',
                ),
                2 => MediaCardGrid(
                  items: person.tvShows,
                  emptyMessage: 'No TV shows found',
                ),
                _ => ActorAboutTab(person: person),
              },
            ),
          ],
        );
      },
    );
  }
}
