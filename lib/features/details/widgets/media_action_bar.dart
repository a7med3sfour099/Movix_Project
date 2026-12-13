
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/Widgets/are_you_sure_dialog.dart';
import 'package:movixapp/features/details/data/media_details.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/library/cubit/library_cubit.dart';
import 'package:movixapp/features/details/widgets/rating_dialog.dart';
import 'package:movixapp/features/auth/widgets/custom_snackbar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:movixapp/features/details/data/rating_database.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/l10n/app_localizations.dart';

extension MediaDetailsX on MediaDetails {
  MediaItem toMediaItem() {
    return MediaItem(
      id: id,
      title: title,
      year: year,
      date: date,
      type: type,
      rating: rating,
      genreId: null,
      image: poster,
    );
  }
}

class MediaActionBar extends StatelessWidget {
  final MediaDetails details;
  final FirebaseAuth? firebaseAuth;
  final RatingDatabase? ratingDatabase;

  const MediaActionBar({
    super.key,
    required this.details,
    this.firebaseAuth,
    this.ratingDatabase,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final auth = firebaseAuth ?? FirebaseAuth.instance;
    final ratings = ratingDatabase ?? RatingDatabase();
    final libraryCubit = context.watch<LibraryCubit>();
    final isFavorite = libraryCubit.isFavorite(details.id, details.type);
    final isInWatchlist = libraryCubit.isInWatchlist(details.id, details.type);
    final isWatched = libraryCubit.isWatched(details.id, details.type);

    final backgroundColor = isDark
        ? AppColors.inputSurface
        : LightColors.quaternary;

    final borderColor = isDark
        ? AppColors.border
        : LightColors.border;

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ActionButton(
              icon: Symbols.star,
              label: l10n.rateNow,
              onTap: () async {
                final isGuest = auth.currentUser?.isAnonymous ?? false;

                if (isGuest) {
                  Navigator.pushNamed(context, '/guest-mode-error');
                  return;
                }

                final userId = auth.currentUser?.uid;
                var oldRating = 0;

                if (userId != null) {
                  oldRating = await ratings.getRating(
                    userId,
                    details.id,
                    details.type,
                  );
                }

                if (!context.mounted) return;

                final rating = await showDialog<int>(
                  context: context,
                  barrierDismissible: true,
                  builder: (_) => RatingDialog(
                    mediaType: details.type,
                    initialRating: oldRating,
                  ),
                );

                if (rating == null) return;

                if (userId != null) {
                  await ratings.saveRating(
                    userId,
                    details.id,
                    details.type,
                    rating,
                  );
                }

                if (context.mounted) {
                  showCustomSnackBar(
                    context,
                    message: '${l10n.selectedRating}: $rating / 5',
                  );
                }
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _ActionButton(
              icon: Symbols.bookmark,
              label: l10n.watchlist,
              selected: isInWatchlist,
              onTap: () {
                final isGuest = auth.currentUser?.isAnonymous ?? false;

                if (isGuest) {
                  Navigator.pushNamed(context, '/guest-mode-error');
                  return;
                }

                if (isInWatchlist) {
                  showDialog(
                    context: context,
                    builder: (dialogContext) => AreYouSureDialog(
                      title: l10n.removeFromWatchlistTitle,
                      description: l10n.removeFromWatchlistDescription,
                      icon: Symbols.bookmark,
                      iconColor: AppColors.danger,
                      iconBackgroundColor: AppColors.dangerBackground,
                      confirmText: l10n.remove,
                      cancelText: l10n.cancel,
                      confirmIcon: Symbols.delete,
                      confirmColor: const Color(0xFF990000),
                      onConfirm: () {
                        Navigator.of(dialogContext).pop();
                        libraryCubit.removeFromWatchlist(details.toMediaItem());
                      },
                    ),
                  );
                } else if (!libraryCubit.toggleWatchlist(
                  details.toMediaItem(),
                )) {
                  showCustomSnackBar(
                    context,
                    message: l10n.alreadyWatchedCannotAddWatchlist,
                  );
                }
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _ActionButton(
              icon: Symbols.favorite,
              label: l10n.favorite,
              selected: isFavorite,
              onTap: () {
                if (isFavorite) {
                  showDialog(
                    context: context,
                    builder: (dialogContext) => AreYouSureDialog(
                      title: l10n.removeFromFavoritesTitle,
                      description: l10n.removeFromFavoritesDescription,
                      icon: Symbols.favorite,
                      iconColor: AppColors.danger,
                      iconBackgroundColor: AppColors.dangerBackground,
                      confirmText: l10n.remove,
                      cancelText: l10n.cancel,
                      confirmIcon: Symbols.delete,
                      confirmColor: const Color(0xFF990000),
                      onConfirm: () {
                        Navigator.of(dialogContext).pop();
                        libraryCubit.removeFromFavorites(details.toMediaItem());
                      },
                    ),
                  );
                } else {
                  final isGuest = auth.currentUser?.isAnonymous ?? false;

                  if (isGuest) {
                    Navigator.pushNamed(context, '/guest-mode-error');
                    return;
                  }

                  libraryCubit.toggleFavorite(details.toMediaItem());
                }
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _ActionButton(
              icon: Symbols.check_circle,
              label: l10n.watched,
              selected: isWatched,
              onTap: () {
                final isGuest = auth.currentUser?.isAnonymous ?? false;

                if (isGuest) {
                  Navigator.pushNamed(context, '/guest-mode-error');
                  return;
                }

                if (isWatched) {
                  showDialog(
                    context: context,
                    builder: (dialogContext) => AreYouSureDialog(
                      title: l10n.removeFromHistoryTitle,
                      description: l10n.removeFromHistoryDescription,
                      icon: Symbols.history,
                      iconColor: AppColors.danger,
                      iconBackgroundColor: AppColors.dangerBackground,
                      confirmText: l10n.remove,
                      cancelText: l10n.cancel,
                      confirmIcon: Symbols.delete,
                      confirmColor: const Color(0xFF990000),
                      onConfirm: () {
                        Navigator.of(dialogContext).pop();
                        libraryCubit.removeFromHistory(details.toMediaItem());
                      },
                    ),
                  );
                } else {
                  libraryCubit.markWatched(details.toMediaItem());
                  showCustomSnackBar(context, message: l10n.addedToHistory);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final primaryColor = Theme.of(context).colorScheme.primary;

    final color = selected
        ? isDark
            ? AppColors.darkSurface
            : Colors.white
        : primaryColor;

    final backgroundColor = selected
        ? primaryColor
        : isDark
            ? AppColors.quaternary
            : LightColors.inputSurface;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 26, fill: selected ? 1 : 0),
            const SizedBox(height: 6),
            FittedBox(
              child: Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
