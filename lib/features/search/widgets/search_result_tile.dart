import 'package:movixapp/core/rating_calc.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/Widgets/media_poster.dart';
import 'package:movixapp/features/actors/screens/actor_profile_screen.dart';
import 'package:movixapp/features/details/views/media_details_view.dart';
import 'package:movixapp/core/services/genres_service.dart';
import 'package:movixapp/features/search/data/search_result.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/l10n/app_localizations.dart';

/// One row of the search results (poster, type badge, title, details, arrow).
class SearchResultTile extends StatelessWidget {
  final SearchResult result;

  /// Called when the row is tapped (used to save the history).
  final VoidCallback? onOpen;

  const SearchResultTile({super.key, required this.result, this.onOpen});

  String _badge(AppLocalizations l10n) {
    if (result.type == 'tv') return l10n.tvShow;

    if (result.type == 'person') {
      return result.gender == 1 ? l10n.actress : l10n.actor;
    }

    return l10n.movie;
  }

  String get _subtitle {
    if (result.isPerson) return result.knownFor.take(3).join(', ');

    final genreMap = GenresService.instance.forType(result.type);

    final genres = result.genreIds
        .map((id) => genreMap[id])
        .whereType<String>()
        .take(2);

    return genres.join(' \u2022 ');
  }

  void _open(BuildContext context) {
    onOpen?.call();
    final Widget screen = result.isPerson
        ? ActorProfileScreen(id: result.id)
        : MediaDetailsView(id: result.id, type: result.type);
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final subtitle = _subtitle;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _open(context),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.quaternary,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            _poster(context),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      _badge(l10n),
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    result.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.disabledText,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  _details(),
                ],
              ),
            ),
            const Icon(Symbols.chevron_right, color: AppColors.disabledText),
          ],
        ),
      ),
    );
  }

  Widget _details() {
    if (result.isPerson) {
      return Text(
        result.department,
        style: const TextStyle(color: AppColors.tertiary, fontSize: 11),
      );
    }
    return Row(
      children: [
        if (result.year != null)
          Text(
            '${result.year}',
            style: const TextStyle(color: AppColors.tertiary, fontSize: 11),
          ),
        if (result.year != null && result.rating > 0)
          const Text(
            '  \u2022  ',
            style: TextStyle(color: AppColors.tertiary, fontSize: 11),
          ),
        if (result.rating > 0) ...[
          const Icon(Symbols.star, size: 13, color: AppColors.primary),
          const SizedBox(width: 3),
          Text(
            toFiveScale(result.rating).toStringAsFixed(1),
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ],
    );
  }

  Widget _poster(BuildContext context) {
    const width = 56.0;
    const height = 80.0;
    final placeholder = Container(
      width: width,
      height: height,
      color: AppColors.cardSurface,
      child: Icon(
        result.isPerson ? Symbols.person : Symbols.movie,
        color: const Color(0xFF5C6B65),
      ),
    );
    // Same upcoming look as Home: gray poster + banner
    if (!result.isPerson) {
      final banner = MediaPoster.isUnreleased(result.date)
          ? MediaPoster.bannerFor(context, result.date)
          : null;
      return SizedBox(
        width: width,
        height: height,
        child: MediaPoster(
          url: result.image,
          bannerText: banner,
          radius: 10,
          compact: true,
          placeholderIcon: Symbols.movie,
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: result.image == null
          ? placeholder
          : Image.network(
              result.image!,
              width: width,
              height: height,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => placeholder,
            ),
    );
  }
}
