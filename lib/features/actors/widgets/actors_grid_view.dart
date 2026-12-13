
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/features/actors/cubit/actors_cubit.dart';
import 'package:movixapp/features/actors/data/actor.dart';
import 'package:movixapp/features/actors/widgets/actor_card.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/l10n/app_localizations.dart';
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
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final baseColor =
        isDark ? AppColors.cardSurface : LightColors.cardSurface;

    final highlightColor =
        isDark ? AppColors.highLight : LightColors.highLight;

    final emptyTextColor =
        isDark ? AppColors.tertiary : LightColors.tertiary;

    return BlocBuilder<ActorsCubit, ActorsState>(
      builder: (context, state) {
        if (state.loading) {
          return _SkeletonGrid(
            baseColor: baseColor,
            highlightColor: highlightColor,
          );
        }

        if (state.error != null) {
          return _ErrorView(
            message: l10n.genericError,
            onRetry: () => context.read<ActorsCubit>().load(),
          );
        }

        if (state.items.isEmpty) {
          return Center(
            child: Text(
              l10n.noActorsFound,
              style: TextStyle(color: emptyTextColor),
            ),
          );
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            const horizontalPadding = 16.0;
            const spacing = 12.0;

            final cellWidth =
                (constraints.maxWidth - horizontalPadding * 2 - spacing) / 2;

            final items = state.items;
            final showFooter = state.loadingMore;
            final totalCount =
                items.length + (showFooter ? _skeletonActors.length : 0);

            return NotificationListener<ScrollNotification>(
              onNotification: (n) {
                debugPrint('Scroll: extentAfter = ${n.metrics.extentAfter}');
                if (n.metrics.extentAfter < 400) {
                  context.read<ActorsCubit>().loadMore();
                }
                return false;
              },
              child: Skeletonizer(
                enabled: showFooter,
                effect: ShimmerEffect(
                  baseColor: baseColor,
                  highlightColor: highlightColor,
                ),
                child: GridView.builder(
                  key: const PageStorageKey('actors_grid'),
                  padding: const EdgeInsets.fromLTRB(
                    horizontalPadding,
                    8,
                    horizontalPadding,
                    24,
                  ),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: spacing,
                    mainAxisSpacing: 16,
                    mainAxisExtent: cellWidth * 1.5 + 56,
                  ),
                  itemCount: totalCount,
                  itemBuilder: (context, index) {
                    // Footer Skeleton
                    if (index >= items.length) {
                      final sk =
                          _skeletonActors[index % _skeletonActors.length];

                      return Skeletonizer(
                        enabled: true,
                        effect: ShimmerEffect(
                          baseColor: baseColor,
                          highlightColor: highlightColor,
                        ),
                        child: IgnorePointer(
                          child: ActorCard(
                            actor: sk,
                            width: double.infinity,
                          ),
                        ),
                      );
                    }

                    // Real items
                    final actor = items[index];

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
            );
          },
        );
      },
    );
  }
}

class _SkeletonGrid extends StatelessWidget {
  final Color baseColor;
  final Color highlightColor;

  const _SkeletonGrid({
    required this.baseColor,
    required this.highlightColor,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const horizontalPadding = 16.0;
        const spacing = 12.0;

        final cellWidth =
            (constraints.maxWidth - horizontalPadding * 2 - spacing) / 2;

        final cellHeight = cellWidth * 1.5 + 56;

        return Skeletonizer(
          enabled: true,
          effect: ShimmerEffect(
            baseColor: baseColor,
            highlightColor: highlightColor,
          ),
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(
              horizontalPadding,
              8,
              horizontalPadding,
              24,
            ),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: spacing,
              mainAxisSpacing: 16,
              mainAxisExtent: cellHeight,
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
      },
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            style: TextStyle(color: textColor),
          ),
          TextButton(
            onPressed: onRetry,
            child: Text(AppLocalizations.of(context)!.tryAgain),
          ),
        ],
      ),
    );
  }
}
