import 'package:flutter/material.dart';
import 'package:movixapp/core/constants/app_colors.dart';

class RecommendationGridSkeleton extends StatelessWidget {
  final int itemCount;

  const RecommendationGridSkeleton({super.key, this.itemCount = 6});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 12.0;
        final cellWidth = (constraints.maxWidth - spacing) / 2;

        return GridView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: spacing,
            mainAxisSpacing: 16,
            mainAxisExtent: cellWidth * 1.5 + 56,
          ),
          itemCount: itemCount,
          itemBuilder: (context, index) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AspectRatio(
                  aspectRatio: 2 / 3,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.quaternary,
                      borderRadius: BorderRadius.all(Radius.circular(14)),
                    ),
                    child: Center(
                      child: CircleAvatar(
                        radius: 24,
                        backgroundColor: AppColors.primary,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 11,
                  width: 75,
                  decoration: BoxDecoration(
                    color: AppColors.quaternary,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  height: 14,
                  width: 110,
                  decoration: BoxDecoration(
                    color: AppColors.quaternary,
                    borderRadius: BorderRadius.circular(6),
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
