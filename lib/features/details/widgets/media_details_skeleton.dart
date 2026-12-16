import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class MediaDetailsSkeleton extends StatelessWidget {
  const MediaDetailsSkeleton({super.key});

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
        padding: const EdgeInsets.only(bottom: 24),
        children: const [
          // Media header
          _MediaHeaderSkeleton(),

          SizedBox(height: 20),

          // Action buttons
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: _ActionBarSkeleton(),
          ),

          SizedBox(height: 24),

          // Trailer section
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: _SectionSkeleton(
              titleWidth: 100,
              child: _SkeletonBox(
                width: double.infinity,
                height: 190,
                radius: 14,
              ),
            ),
          ),

          SizedBox(height: 26),

          // Tabs
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: _TabsSkeleton(),
          ),

          SizedBox(height: 24),

          // Watch section
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: _SectionSkeleton(
              titleWidth: 120,
              child: _SkeletonBox(
                width: double.infinity,
                height: 95,
                radius: 14,
              ),
            ),
          ),

          SizedBox(height: 26),

          // Tab content
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: _AboutSkeleton(),
          ),
        ],
      ),
    );
  }
}

class _MediaHeaderSkeleton extends StatelessWidget {
  const _MediaHeaderSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SkeletonBox(width: double.infinity, height: 210, radius: 0),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SkeletonBox(width: 112, height: 165, radius: 12),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    SizedBox(height: 4),
                    _SkeletonBox(width: 180, height: 21, radius: 6),
                    SizedBox(height: 13),
                    _SkeletonBox(width: 125, height: 12, radius: 5),
                    SizedBox(height: 10),
                    _SkeletonBox(width: 150, height: 12, radius: 5),
                    SizedBox(height: 10),
                    _SkeletonBox(width: 95, height: 12, radius: 5),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActionBarSkeleton extends StatelessWidget {
  const _ActionBarSkeleton();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Expanded(child: _SkeletonBox(height: 44, radius: 12)),
        SizedBox(width: 10),
        _SkeletonBox(width: 44, height: 44, radius: 12),
        SizedBox(width: 10),
        _SkeletonBox(width: 44, height: 44, radius: 12),
      ],
    );
  }
}

class _TabsSkeleton extends StatelessWidget {
  const _TabsSkeleton();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Expanded(child: _SkeletonBox(height: 28, radius: 6)),
        SizedBox(width: 16),
        Expanded(child: _SkeletonBox(height: 28, radius: 6)),
        SizedBox(width: 16),
        Expanded(child: _SkeletonBox(height: 28, radius: 6)),
      ],
    );
  }
}

class _AboutSkeleton extends StatelessWidget {
  const _AboutSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        _SkeletonBox(width: 115, height: 22, radius: 6),
        SizedBox(height: 16),
        _SkeletonBox(width: double.infinity, height: 12, radius: 5),
        SizedBox(height: 9),
        _SkeletonBox(width: double.infinity, height: 12, radius: 5),
        SizedBox(height: 9),
        _SkeletonBox(width: 220, height: 12, radius: 5),
        SizedBox(height: 24),
        _SkeletonBox(width: 100, height: 20, radius: 6),
        SizedBox(height: 14),
        _SkeletonBox(width: double.infinity, height: 12, radius: 5),
        SizedBox(height: 9),
        _SkeletonBox(width: 170, height: 12, radius: 5),
      ],
    );
  }
}

class _SectionSkeleton extends StatelessWidget {
  final double titleWidth;
  final Widget child;

  const _SectionSkeleton({required this.titleWidth, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SkeletonBox(width: titleWidth, height: 22, radius: 6),
        const SizedBox(height: 14),
        child,
      ],
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  final double width;
  final double height;
  final double radius;

  const _SkeletonBox({
    this.width = double.infinity,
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
