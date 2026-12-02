import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/features/actors/cubit/actors_cubit.dart';
import 'package:movixapp/features/actors/data/actor.dart';
import 'package:movixapp/features/actors/widgets/actor_card.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:skeletonizer/skeletonizer.dart';

const _skeletonActors = [
  Actor(
    id: 0,
    name: 'Loading Actor Name',
    department: 'Acting',
    gender: 0,
    popularity: 0,
    knownFor: ['Popular Movie'],
  ),
  Actor(
    id: 0,
    name: 'Loading Actor Name',
    department: 'Acting',
    gender: 0,
    popularity: 0,
    knownFor: ['Popular Movie'],
  ),
  Actor(
    id: 0,
    name: 'Loading Actor Name',
    department: 'Acting',
    gender: 0,
    popularity: 0,
    knownFor: ['Popular Movie'],
  ),
  Actor(
    id: 0,
    name: 'Loading Actor Name',
    department: 'Acting',
    gender: 0,
    popularity: 0,
    knownFor: ['Popular Movie'],
  ),
];

class ActorsGridView extends StatelessWidget {
  final void Function(int actorId)? onActorTap;

  const ActorsGridView({super.key, this.onActorTap});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ActorsCubit, ActorsState>(
      builder: (context, state) {
        if (state.loading) {
          return Skeletonizer(
            enabled: true,
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 16,
                mainAxisExtent: 324,
              ),
              itemCount: _skeletonActors.length,
              itemBuilder: (context, index) {
                return IgnorePointer(
                  child: ActorCard(
                    actor: _skeletonActors[index],
                    width: double.infinity,
                  ),
                );
              },
            ),
          );
        }
        if (state.error != null) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(state.error!, style: const TextStyle(color: Colors.white)),
                TextButton(
                  onPressed: () => context.read<ActorsCubit>().load(),
                  child: const Text('Try again'),
                ),
              ],
            ),
          );
        }
        if (state.items.isEmpty) {
          return const Center(
            child: Text(
              'No actors found',
              style: TextStyle(color: AppColors.tertiary),
            ),
          );
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            const horizontalPadding = 16.0;
            const spacing = 12.0;
            final cellWidth =
                (constraints.maxWidth - horizontalPadding * 2 - spacing) / 2;

            return Stack(
              children: [
                NotificationListener<ScrollNotification>(
                  onNotification: (n) {
                    if (n.metrics.extentAfter < 500) {
                      context.read<ActorsCubit>().loadMore();
                    }
                    return false;
                  },
                  child: GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: spacing,
                      mainAxisSpacing: 16,
                      mainAxisExtent: cellWidth * 1.5 + 56,
                    ),
                    itemCount:
                        state.items.length +
                        (state.loadingMore ? _skeletonActors.length : 0),
                    itemBuilder: (context, index) {
                      if (index >= state.items.length) {
                        final skeletonIndex = index - state.items.length;

                        return Skeletonizer(
                          enabled: true,
                          child: IgnorePointer(
                            child: ActorCard(
                              actor: _skeletonActors[skeletonIndex],
                              width: double.infinity,
                            ),
                          ),
                        );
                      }
                      final actor = state.items[index];

                      return ActorCard(
                        actor: actor,
                        width: double.infinity,
                        onTap: onActorTap == null
                            ? null
                            : () => onActorTap!(actor.id),
                      );
                    },
                  ),
                ),
                if (state.loadingMore)
                  const Positioned(
                    left: 0,
                    right: 0,
                    bottom: 8,
                    child: Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}
