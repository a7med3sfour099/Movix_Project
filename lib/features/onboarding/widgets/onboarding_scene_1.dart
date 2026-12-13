import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/features/onboarding/data/onboarding_data.dart';
import 'package:movixapp/features/onboarding/widgets/onboarding_parts.dart';
import 'package:movixapp/l10n/app_localizations.dart';

/// Page 1: two tilted posters and the "Set your scene" card.
class OnboardingScene1 extends StatelessWidget {
  final OnboardingData? data;

  const OnboardingScene1({super.key, required this.data});

  String? _trendingPoster(int index) {
    final list = data?.trending ?? [];
    return index < list.length ? list[index].image : null;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final center = data?.featured.poster;
    final left = _trendingPoster(1);
    final right = _trendingPoster(0);

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0.0, -0.3),
            radius: 1.0,
            colors: isDark
                ? const [
                    AppColors.onboardingGradientStart,
                    AppColors.background,
                  ]
                : const [Color(0xFFE5F0E9), LightColors.background],
          ),
        ),
        child: LayoutBuilder(
          builder: (context, c) {
            final w = c.maxWidth;
            final h = c.maxHeight;

            final heightCenter = h * 0.54;
            final heightSide = h * 0.45;
            final widthCenter = heightCenter * 2 / 3;

            return Stack(
              children: [
                Positioned(
                  left: w * 0.03,
                  top: h * 0.07,
                  width: heightSide * 2 / 3,
                  height: heightSide,
                  child: Transform.rotate(
                    angle: -math.pi / 22,
                    child: PosterImage(url: left),
                  ),
                ),

                Positioned(
                  right: w * 0.03,
                  top: h * 0.07,
                  width: heightSide * 2 / 3,
                  height: heightSide,
                  child: Transform.rotate(
                    angle: math.pi / 22,
                    child: PosterImage(url: right),
                  ),
                ),

                Positioned(
                  left: (w - widthCenter) / 2,
                  top: h * 0.02,
                  width: widthCenter,
                  height: heightCenter,
                  child: PosterImage(url: center),
                ),

                Positioned(
                  left: w * 0.06,
                  right: w * 0.06,
                  bottom: h * 0.05,
                  child: _sceneCard(context),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _sceneCard(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final primary = Theme.of(context).colorScheme.primary;

    return GlassCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.setYourScene,
                  style: const TextStyle(
                    fontFamily: 'JakartaSans',
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Icon(
                Symbols.auto_awesome,
                color: primary.withValues(alpha: 0.8),
                size: 20,
              ),
            ],
          ),

          const SizedBox(height: 2),

          Text(
            l10n.pickTypeAndGenres,
            style: TextStyle(
              fontFamily: 'JakartaSans',
              color: Colors.white.withValues(alpha: 0.55),
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 12),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _SceneChip(label: l10n.movie, icon: Symbols.movie),
              _SceneChip(label: l10n.tvShow, icon: Symbols.tv),
              _SceneChip(label: l10n.scienceFictionGenre),
              _SceneChip(label: l10n.mysteryGenre),
              _SceneChip(label: l10n.romanceGenre),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Icon(Symbols.tune, size: 14, color: primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.trendingTopRatedUpcoming,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'JakartaSans',
                    color: primary.withValues(alpha: 0.9),
                    fontSize: 10,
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

class _SceneChip extends StatelessWidget {
  final String label;
  final IconData? icon;

  const _SceneChip({required this.label, this.icon});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primary.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: primary),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'JakartaSans',
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
