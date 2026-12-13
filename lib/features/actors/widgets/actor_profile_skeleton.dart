
import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/features/actors/widgets/stat_boxes.dart';

class ActorProfileSkeleton extends StatelessWidget {
  const ActorProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;

    final baseColor = isDark
        ? AppColors.cardSurface
        : LightColors.inputSurface;

    final highlightColor = isDark
        ? AppColors.highLight
        : LightColors.border;

    final surfaceColor = isDark
        ? AppColors.quaternary
        : LightColors.inputSurface;

    final borderColor = isDark
        ? AppColors.border
        : LightColors.border;

    final skeletonTextColor = isDark
        ? Colors.white
        : LightColors.secondary;

    final gradientColor = isDark
        ? AppColors.darkSurface
        : LightColors.secondary;

    return Skeletonizer(
      enabled: true,
      effect: ShimmerEffect(
        baseColor: baseColor,
        highlightColor: highlightColor,
      ),
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          // ActorHero
          SizedBox(
            height: 440,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(color: surfaceColor),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.4, 1],
                      colors: [
                        Colors.transparent,
                        gradientColor,
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 8,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Popularity Chip
                      Container(
                        width: 120,
                        height: 28,
                        decoration: BoxDecoration(
                          color: primaryColor.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Name
                      Container(
                        width: 200,
                        height: 34,
                        decoration: BoxDecoration(
                          color: skeletonTextColor.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // StatBoxes
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: StatBoxes(
              stats: const [
                ('Age', '35 Years'),
                ('Born', 'January 01, 1990'),
                ('Birthplace', 'Los Angeles, CA'),
              ],
            ),
          ),

          // Underline Tabs
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (var i = 0; i < 3; i++)
                  Container(
                    width: 80,
                    height: 20,
                    decoration: BoxDecoration(
                      color: skeletonTextColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
          ),

          // About Content
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Aliases Card Skeleton
                Container(
                  width: double.infinity,
                  height: 100,
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: borderColor),
                  ),
                ),
                const SizedBox(height: 24),

                // Biography Title
                Container(
                  width: 120,
                  height: 20,
                  decoration: BoxDecoration(
                    color: skeletonTextColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 12),

                // Biography Text
                Container(
                  width: double.infinity,
                  height: 14,
                  decoration: BoxDecoration(
                    color: skeletonTextColor.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  width: double.infinity,
                  height: 14,
                  decoration: BoxDecoration(
                    color: skeletonTextColor.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  width: 200,
                  height: 14,
                  decoration: BoxDecoration(
                    color: skeletonTextColor.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
