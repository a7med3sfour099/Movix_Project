import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/Widgets/are_you_sure_dialog.dart';
import 'package:movixapp/Widgets/custom_text.dart';
import 'package:movixapp/Widgets/media_poster.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class HistoryCard extends StatelessWidget {
  final MediaItem item;

  /// True when the item is already in the favorites (the button turns grey).
  final bool isFavorite;
  final VoidCallback onDelete;
  final VoidCallback onFavorite;
  final VoidCallback? onTap;

  const HistoryCard({
    super.key,
    required this.item,
    required this.isFavorite,
    required this.onDelete,
    required this.onFavorite,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final overlayColor = Colors.black.withValues(alpha: 0.68);
    final deleteBackground = colorScheme.surface.withValues(alpha: 0.95);
    final deleteBorder = colorScheme.outlineVariant;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              MediaPoster(url: item.image),
              if (item.year.isNotEmpty)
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
                      item.year,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              Positioned(
                top: 8,
                right: 8,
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
                        item.rating,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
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
                          title: l10n.deleteFromHistoryTitle,
                          description: l10n.removeHistoryItemConfirmation,
                          icon: Symbols.history,
                          confirmIcon: Symbols.delete,
                          confirmText: l10n.remove,
                          cancelText: l10n.cancel,
                          confirmColor: colorScheme.error,
                          onConfirm: () {
                            Navigator.of(dialogContext).pop();
                            onDelete();
                          },
                          onCancel: () => Navigator.of(dialogContext).pop(),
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
                        color: colorScheme.error,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            text: item.title,
                            color: colorScheme.onSurface,
                            size: 14,
                            weight: FontWeight.bold,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const Gap(8),
                          CustomText(
                            text: item.type == 'tv'
                                ? l10n.tvShows
                                : (item.date.isNotEmpty ? item.date : ''),
                            color: colorScheme.onSurfaceVariant,
                            size: 13,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Gap(12),
                SizedBox(
                  width: double.infinity,
                  height: 40,
                  child: ElevatedButton(
                    onPressed: onFavorite,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isFavorite
                          ? colorScheme.primary.withValues(alpha: 0.12)
                          : colorScheme.primary,
                      foregroundColor: isFavorite
                          ? colorScheme.primary
                          : colorScheme.onPrimary,
                      side: isFavorite
                          ? BorderSide(
                              color: colorScheme.primary.withValues(
                                alpha: 0.65,
                              ),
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
                      isFavorite ? l10n.inFavorites : l10n.addToFavorites,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
