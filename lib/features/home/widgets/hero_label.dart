
import 'package:flutter/material.dart';
import 'package:movixapp/core/constants/app_colors.dart';

class HeroGenreLabel extends StatelessWidget {
  final String genre;

  const HeroGenreLabel({super.key, required this.genre});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor = isDark
        ? const Color(0x990F1F1A)
        : LightColors.secondary.withValues(alpha: 0.85);

    final textColor = isDark
        ? Colors.white
        : LightColors.background;

    return Container(
      constraints: const BoxConstraints(maxWidth: 140),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        genre,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.w300,
        ),
      ),
    );
  }
}
