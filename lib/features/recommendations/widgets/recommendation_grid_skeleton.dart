import 'package:flutter/material.dart';

class RecommendationGridSkeleton extends StatelessWidget {
  final int itemCount;

  const RecommendationGridSkeleton({super.key, this.itemCount = 6});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final skeletonColor = colorScheme.surfaceContainerHighest;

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
                AspectRatio(
                  aspectRatio: 2 / 3,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: skeletonColor,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: CircleAvatar(
                        radius: 24,
                        backgroundColor: colorScheme.primary,
                        child: CircularProgressIndicator(
                          color: colorScheme.onPrimary,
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
                    color: skeletonColor,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  height: 14,
                  width: 110,
                  decoration: BoxDecoration(
                    color: skeletonColor,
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
