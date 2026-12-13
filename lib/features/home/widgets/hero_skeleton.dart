
import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:movixapp/core/constants/app_colors.dart';

class HeroSkeleton extends StatelessWidget {
  const HeroSkeleton({super.key});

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

    final posterColor = isDark
        ? AppColors.quaternary
        : LightColors.inputSurface;

    final skeletonTextColor = isDark
        ? Colors.white
        : LightColors.secondary;

    return Skeletonizer(
      enabled: true,
      effect: ShimmerEffect(
        baseColor: baseColor,
        highlightColor: highlightColor,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: AspectRatio(
              aspectRatio: 0.95,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(color: posterColor),

                  // Badges
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      width: 80,
                      height: 24,
                      decoration: BoxDecoration(
                        color: skeletonTextColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      width: 50,
                      height: 24,
                      decoration: BoxDecoration(
                        color: skeletonTextColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Genre & Year
          Container(
            width: 150,
            height: 12,
            decoration: BoxDecoration(
              color: primaryColor.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 4),

          // Hero Title
          Container(
            width: double.infinity,
            height: 28,
            decoration: BoxDecoration(
              color: skeletonTextColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(height: 4),

          // Hero Description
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
          const SizedBox(height: 14),

          // Buttons
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: posterColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: primaryColor.withValues(alpha: 0.3),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
