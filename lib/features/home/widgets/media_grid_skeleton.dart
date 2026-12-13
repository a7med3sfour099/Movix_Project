
import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:movixapp/core/constants/app_colors.dart';

class MediaGridSkeleton extends StatelessWidget {
  const MediaGridSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final primaryColor = Theme.of(context).colorScheme.primary;

    final posterColor = isDark
        ? AppColors.quaternary
        : LightColors.inputSurface;

    final skeletonTextColor = isDark
        ? Colors.white
        : LightColors.secondary;

    return Skeletonizer(
      enabled: true,
      child: GridView.builder(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 16,
          mainAxisExtent: 280,
        ),
        itemCount: 4,
        itemBuilder: (context, index) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Poster
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: posterColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // Title
              Container(
                width: double.infinity,
                height: 14,
                decoration: BoxDecoration(
                  color: skeletonTextColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 4),

              // Rating & Year
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 10,
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 40,
                    height: 10,
                    decoration: BoxDecoration(
                      color: skeletonTextColor.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
