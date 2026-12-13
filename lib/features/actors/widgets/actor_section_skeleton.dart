
import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/features/actors/data/actor.dart';
import 'package:movixapp/features/actors/widgets/actor_card.dart';

const _dummyActors = [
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

class ActorSectionSkeleton extends StatelessWidget {
  const ActorSectionSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final baseColor =
        isDark ? AppColors.cardSurface : LightColors.cardSurface;

    final highlightColor =
        isDark ? AppColors.highLight : LightColors.highLight;

    return Skeletonizer(
      enabled: true,
      effect: ShimmerEffect(
        baseColor: baseColor,
        highlightColor: highlightColor,
      ),
      child: SizedBox(
        height: 290,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: _dummyActors.length,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (context, index) {
            return IgnorePointer(
              child: ActorCard(actor: _dummyActors[index], width: 150),
            );
          },
        ),
      ),
    );
  }
}
