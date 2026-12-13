
import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:movixapp/core/constants/app_colors.dart';

class ExploreSkeleton extends StatelessWidget {
  const ExploreSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final baseColor = isDark
        ? AppColors.cardSurface
        : LightColors.inputSurface;

    final highlightColor = isDark
        ? AppColors.highLight
        : LightColors.border;

    final skeletonColor = isDark
        ? AppColors.tertiary
        : LightColors.tertiary;

    return Skeletonizer(
      enabled: true,
      effect: ShimmerEffect(
        baseColor: baseColor,
        highlightColor: highlightColor,
      ),
      child: Container(
        width: 80,
        height: 12,
        decoration: BoxDecoration(
          color: skeletonColor.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }
}
