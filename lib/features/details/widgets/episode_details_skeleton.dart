import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class EpisodeDetailsSkeleton extends StatelessWidget {
  const EpisodeDetailsSkeleton({super.key});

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
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Episode still
                const _SkeletonBox(
                  width: double.infinity,
                  height: 190,
                  radius: 18,
                ),

                const SizedBox(height: 24),

                // Episode title
                const _SkeletonBox(width: 220, height: 25, radius: 6),

                const SizedBox(height: 16),

                // Episode metadata
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: const [
                    _SkeletonBox(width: 105, height: 38, radius: 12),
                    _SkeletonBox(width: 105, height: 38, radius: 12),
                    _SkeletonBox(width: 85, height: 38, radius: 12),
                    _SkeletonBox(width: 90, height: 38, radius: 12),
                  ],
                ),

                const SizedBox(height: 30),

                // Overview
                const _SkeletonSectionTitle(width: 115),
                const SizedBox(height: 14),
                const _SkeletonBox(
                  width: double.infinity,
                  height: 12,
                  radius: 6,
                ),
                const SizedBox(height: 9),
                const _SkeletonBox(
                  width: double.infinity,
                  height: 12,
                  radius: 6,
                ),
                const SizedBox(height: 9),
                const _SkeletonBox(width: 230, height: 12, radius: 6),

                const SizedBox(height: 32),

                // Guest Stars
                const _SkeletonPeopleSection(),

                const SizedBox(height: 30),

                // Cast
                const _SkeletonPeopleSection(),

                const SizedBox(height: 30),

                // Crew
                const _SkeletonPeopleSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SkeletonSectionTitle extends StatelessWidget {
  final double width;

  const _SkeletonSectionTitle({required this.width});

  @override
  Widget build(BuildContext context) {
    return _SkeletonBox(width: width, height: 23, radius: 6);
  }
}

class _SkeletonPeopleSection extends StatelessWidget {
  const _SkeletonPeopleSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SkeletonSectionTitle(width: 125),
        const SizedBox(height: 14),
        SizedBox(
          height: 190,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 5,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (_, _) => const _SkeletonPersonCard(),
          ),
        ),
      ],
    );
  }
}

class _SkeletonPersonCard extends StatelessWidget {
  const _SkeletonPersonCard();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 116,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SkeletonBox(width: 116, height: 116, radius: 12),
          SizedBox(height: 9),
          _SkeletonBox(width: 100, height: 12, radius: 5),
          SizedBox(height: 7),
          _SkeletonBox(width: 75, height: 10, radius: 5),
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
