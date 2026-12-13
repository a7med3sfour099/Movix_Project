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
                      Positioned(top: 8, left: 8, child: genreLabel(genre)),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: ratingBadge(item.rating),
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
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Icon(
                  Symbols.chevron_right,
                  size: 16,
                  color: AppColors.mutedText,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget genreLabel(String genre) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 80),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0x990F1F1A),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        genre,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w300,
        ),
      ),
    );
  }

  Widget ratingBadge(String rating) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0x990F1F1A),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Symbols.star, size: 12, fill: 1, color: AppColors.primary),
          const SizedBox(width: 3),
          Text(
            rating,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
