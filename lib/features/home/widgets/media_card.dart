import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/Widgets/media_poster.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/core/services/genres_service.dart';
import 'package:movixapp/features/actors/screens/actor_profile_screen.dart';
import 'package:movixapp/features/details/views/media_details_view.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class MediaCard extends StatelessWidget {
  final MediaItem item;
  final bool upcoming;
  final double width;
  final VoidCallback? onTap;

  const MediaCard({
    super.key,
    required this.item,
    this.upcoming = false,
    this.width = 150,
    this.onTap,
  });

  void _open(BuildContext context) {
    final Widget screen = item.type == 'person'
        ? ActorProfileScreen(id: item.id)
        : MediaDetailsView(id: item.id, type: item.type);
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final primaryColor = Theme.of(context).colorScheme.primary;

    final titleColor = isDark ? AppColors.secondary : LightColors.secondary;

    final mutedColor = isDark ? AppColors.mutedText : LightColors.mutedText;

    final typeName = item.type == 'tv' ? l10n.tvType : l10n.movieType;

    final greenLine = [
      typeName,
      if (item.year.isNotEmpty) item.year,
    ].join(' \u2022 ');

    // Only titles that really are not out yet get the banner.
    final banner =
        (MediaPoster.isUnreleased(item.date) || (upcoming && item.date.isEmpty))
        ? MediaPoster.bannerFor(context, item.date)
        : null;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap ?? () => _open(context),
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BlocBuilder<GenresService, GenresState>(
              bloc: GenresService.instance,
              builder: (context, state) {
                final genre =
                    GenresService.instance.nameFor(item.type, item.genreId) ??
                    '';

                return MediaPoster(
                  url: item.image,
                  bannerText: banner,
                  overlays: [
                    if (genre.isNotEmpty)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: genreLabel(context, genre),
                      ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: ratingBadge(context, item.rating),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 8),
            Text(
              greenLine,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: primaryColor,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              textDirection: Directionality.of(context),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    softWrap: true,
                    textDirection: Directionality.of(context),
                    style: TextStyle(
                      color: titleColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Symbols.chevron_right, size: 16, color: mutedColor),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget genreLabel(BuildContext context, String genre) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor = isDark
        ? const Color(0x990F1F1A)
        : LightColors.secondary.withValues(alpha: 0.85);

    final textColor = isDark ? Colors.white : LightColors.background;

    return Container(
      constraints: const BoxConstraints(maxWidth: 80),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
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
          fontSize: 11,
          fontWeight: FontWeight.w300,
        ),
      ),
    );
  }

  Widget ratingBadge(BuildContext context, String rating) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor = isDark
        ? const Color(0x990F1F1A)
        : LightColors.secondary.withValues(alpha: 0.85);

    final primaryColor = Theme.of(context).colorScheme.primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Symbols.star, size: 12, fill: 1, color: primaryColor),
          const SizedBox(width: 3),
          Text(
            rating,
            style: TextStyle(
              color: primaryColor,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
