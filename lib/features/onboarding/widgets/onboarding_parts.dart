import 'package:flutter/material.dart';
import 'package:movixapp/core/constants/app_colors.dart';

/// A glass-style card used across onboarding scenes.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        // Keep the cinematic dark card in both themes
        // because its scene content uses light-colored text.
        color: isDark
            ? const Color(0xFF0E1F1B).withValues(alpha: 0.88)
            : LightColors.darkSurface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.25),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.12),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// An image with rounded corners (from assets or the network).
/// Displays a theme-aware fallback when the image is unavailable.
class PosterImage extends StatelessWidget {
  final String? url;
  final double radius;

  const PosterImage({super.key, required this.url, this.radius = 16});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final fallback = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFF1D4A40), Color(0xFF0E1F1B)]
              : const [Color(0xFFD0DED6), Color(0xFFBDD5C7)],
        ),
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: url == null
          ? fallback
          : url!.startsWith('assets/')
          ? Image.asset(
              url!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => fallback,
            )
          : Image.network(
              url!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => fallback,
            ),
    );
  }
}
