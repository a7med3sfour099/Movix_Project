import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class SeasonDetailsSkeleton extends StatelessWidget {
  const SeasonDetailsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final baseColor = isDark
        ? const Color(0xFF1B302A)
        : const Color(0xFFE2E5E9);

    final highlightColor = isDark
        ? const Color(0xFF385047)
        : const Color(0xFFF7F8FA);

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      period: const Duration(milliseconds: 1400),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          // Season header
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SkeletonBox(width: 125, height: 180, radius: 12),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    SizedBox(height: 4),
                    _SkeletonBox(width: 180, height: 22, radius: 6),
                    SizedBox(height: 14),
                    _SkeletonBox(width: 115, height: 13, radius: 5),
                    SizedBox(height: 12),
                    _SkeletonBox(width: 105, height: 13, radius: 5),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // Season overview
          const _SkeletonBox(width: double.infinity, height: 12, radius: 5),
          const SizedBox(height: 9),
          const _SkeletonBox(width: double.infinity, height: 12, radius: 5),
          const SizedBox(height: 9),
          const _SkeletonBox(width: 230, height: 12, radius: 5),

          const SizedBox(height: 28),

          // Episodes heading
          const _SkeletonBox(width: 110, height: 24, radius: 6),
          const SizedBox(height: 18),

          // Episode cards
          ...List.generate(
            5,
            (_) => const Padding(
              padding: EdgeInsets.only(bottom: 18),
              child: _EpisodeCardSkeleton(),
            ),
          ),
        ],
      ),
    );
  }
}

class _EpisodeCardSkeleton extends StatelessWidget {
  const _EpisodeCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SkeletonBox(width: 116, height: 66, radius: 10),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                SizedBox(height: 2),
                _SkeletonBox(width: 175, height: 14, radius: 5),
                SizedBox(height: 9),
                _SkeletonBox(width: 95, height: 11, radius: 5),
                SizedBox(height: 10),
                _SkeletonBox(width: double.infinity, height: 10, radius: 5),
                SizedBox(height: 7),
                _SkeletonBox(width: 150, height: 10, radius: 5),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  final double width;
  final double height;
  final double radius;

  const _SkeletonBox({
    required this.width,
    required this.height,
    required this.radius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
