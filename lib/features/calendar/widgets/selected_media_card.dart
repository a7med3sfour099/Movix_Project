
import 'package:movixapp/core/rating_calc.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/Widgets/custom_text.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/features/search/data/search_result.dart';

class SelectedMediaCard extends StatelessWidget {
  final SearchResult media;

  const SelectedMediaCard({super.key, required this.media});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final backgroundColor = isDark
        ? AppColors.inputSurface
        : LightColors.quaternary;

    final borderColor = theme.colorScheme.primary;

    final textColor = theme.colorScheme.onSurface;

    final secondaryTextColor = isDark
        ? AppColors.subtleText
        : LightColors.subtleText;

    final ratingBackgroundColor = isDark
        ? AppColors.quaternary
        : LightColors.darkSurface;

    final typeBackgroundColor = isDark
        ? AppColors.cardSurface
        : LightColors.inputSurface;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: Row(
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: media.image != null
                    ? Image.network(
                        media.image!,
                        width: 48,
                        height: 68,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            _posterPlaceholder(context),
                      )
                    : _posterPlaceholder(context),
              ),
              if (media.rating > 0)
                Positioned(
                  top: 4,
                  left: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: ratingBackgroundColor.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      toFiveScale(media.rating).toStringAsFixed(1),
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const Gap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  text: media.title,
                  size: 15,
                  weight: FontWeight.bold,
                  color: textColor,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const Gap(4),
                CustomText(
                  text: media.year != null ? '${media.year}' : media.date,
                  size: 12,
                  color: secondaryTextColor,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: typeBackgroundColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: CustomText(
              text: media.type == 'tv' ? 'Tv Show' : 'Movie',
              size: 11,
              weight: FontWeight.w600,
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _posterPlaceholder(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: 48,
      height: 68,
      color: isDark ? AppColors.cardSurface : LightColors.inputSurface,
      child: Center(
        child: Icon(
          Symbols.movie,
          color: theme.colorScheme.primary,
          size: 24,
        ),
      ),
    );
  }
}
