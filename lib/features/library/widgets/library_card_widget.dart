import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/Widgets/are_you_sure_dialog.dart';
import 'package:movixapp/Widgets/media_poster.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class LibraryCard extends StatelessWidget {
  final MediaItem item;
  final bool isFavoriteTab;
  final bool isWatched;
  final bool isInWatchlist;
  final VoidCallback onDelete;
  final VoidCallback onTap;
  final VoidCallback onToggleHistory;
  final VoidCallback onToggleWatchlist;

  const LibraryCard({
    super.key,
    required this.item,
    required this.isFavoriteTab,
    required this.isWatched,
    required this.isInWatchlist,
    required this.onDelete,
    required this.onTap,
    required this.onToggleHistory,
    required this.onToggleWatchlist,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final year = item.year;
    final rating = item.rating;

    final overlayColor = Colors.black.withValues(alpha: 0.68);
    final deleteBackground = colorScheme.surface.withValues(alpha: 0.95);
    final deleteBorder = colorScheme.outlineVariant;
    final deleteIconColor = colorScheme.error;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              MediaPoster(
                url: item.image,
                overlays: [
                  if (year.isNotEmpty)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: overlayColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          year,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: isFavoriteTab ? null : 8,
                    bottom: isFavoriteTab ? 8 : null,
                    right: isFavoriteTab ? null : 8,
                    left: isFavoriteTab ? 8 : null,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: overlayColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Symbols.star,
                            size: 12,
                            fill: 1,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            rating,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (isFavoriteTab && !isWatched)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: onToggleWatchlist,
                          customBorder: const CircleBorder(),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: isInWatchlist
                                  ? colorScheme.primary
                                  : overlayColor,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isInWatchlist
                                    ? colorScheme.primary
                                    : Colors.white.withValues(alpha: 0.65),
                              ),
                            ),
                            child: Icon(
                              Symbols.bookmark,
                              size: 18,
                              fill: isInWatchlist ? 1 : 0,
                              color: isInWatchlist
                                  ? colorScheme.onPrimary
                                  : Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              Positioned(
                bottom: 8,
                right: 8,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (dialogContext) => AreYouSureDialog(
                          title: isFavoriteTab
                              ? l10n.removeFromFavoritesTitle
                              : l10n.removeFromWatchlistTitle,
                          description: isFavoriteTab
                              ? l10n.removeMovieFromFavoritesConfirmation
                              : l10n.removeMovieFromWatchlistConfirmation,
                          icon: isFavoriteTab
                              ? Symbols.favorite
                              : Symbols.bookmark,
                          confirmText: l10n.remove,
                          cancelText: l10n.cancel,
                          confirmIcon: Symbols.delete,
                          confirmColor: colorScheme.error,
                          onConfirm: () {
                            Navigator.of(dialogContext).pop();
                            onDelete();
                          },
                        ),
                      );
                    },
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: deleteBackground,
                        shape: BoxShape.circle,
                        border: Border.all(color: deleteBorder),
                      ),
                      child: Icon(
                        Symbols.delete,
                        size: 18,
                        color: deleteIconColor,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            item.type == 'tv'
                ? l10n.tvShows
                : (item.date.isNotEmpty ? item.date : ''),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontSize: 12,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 40,
            child: ElevatedButton(
              onPressed: onToggleHistory,
              style: ElevatedButton.styleFrom(
                backgroundColor: isWatched
                    ? colorScheme.primary.withValues(alpha: 0.12)
                    : colorScheme.primary,
                foregroundColor: isWatched
                    ? colorScheme.primary
                    : colorScheme.onPrimary,
                side: isWatched
                    ? BorderSide(
                        color: colorScheme.primary.withValues(alpha: 0.65),
                        width: 1.2,
                      )
                    : BorderSide.none,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: Text(
                isWatched ? l10n.inHistory : l10n.addToHistory,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
