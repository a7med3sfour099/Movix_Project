
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/Widgets/are_you_sure_dialog.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/features/auth/widgets/custom_snackbar.dart';
import 'package:movixapp/features/details/views/media_details_view.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/home/data/movie_details.dart';
import 'package:movixapp/features/library/cubit/library_cubit.dart';
import 'package:movixapp/features/Errors/guest_mode_error_view.dart';
import 'package:movixapp/core/services/auth_service.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class HeroActionButtons extends StatelessWidget {
  final Movie movie;
  final bool? isGuest;

  const HeroActionButtons({super.key, required this.movie, this.isGuest});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _TrailerButton(movie: movie)),
        const Gap(10),
        _SaveButton(movie: movie, isGuest: isGuest),
      ],
    );
  }
}

class _TrailerButton extends StatelessWidget {
  final Movie movie;

  const _TrailerButton({required this.movie});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return ElevatedButton.icon(
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MediaDetailsView(id: movie.id, type: 'movie'),
        ),
      ),
      icon: const Icon(Symbols.play_arrow, size: 22, fill: 1),
      label: Text(
        l10n.watchTrailer,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

class _SaveButton extends StatelessWidget {
  final Movie movie;
  final bool? isGuest;

  const _SaveButton({required this.movie, this.isGuest});

  MediaItem _toItem() => MediaItem(
    id: movie.id,
    title: movie.title,
    year: movie.year,
    date: movie.year,
    type: 'movie',
    rating: movie.rating,
    image: movie.image,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.watch<LibraryCubit>();
    final saved = cubit.isInWatchlist(movie.id, 'movie');

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;

    final backgroundColor = saved
        ? primaryColor
        : isDark
            ? AppColors.quaternary
            : LightColors.inputSurface;

    final iconColor = saved
        ? Theme.of(context).colorScheme.onPrimary
        : primaryColor;

    return InkWell(
      onTap: () {
        if (isGuest ?? authService.value.isGuest) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const GuestModeErrorView()),
          );
          return;
        }

        if (saved) {
          showDialog(
            context: context,
            builder: (dialogContext) => AreYouSureDialog(
              title: l10n.removeFromWatchlistTitle,
              description: l10n.removeMovieFromWatchlistConfirmation,
              icon: Symbols.bookmark,
              iconColor: AppColors.danger,
              iconBackgroundColor: AppColors.dangerBackground,
              confirmText: l10n.remove,
              cancelText: l10n.cancel,
              confirmIcon: Symbols.delete,
              confirmColor: const Color(0xFF990000),
              onConfirm: () {
                Navigator.of(dialogContext).pop();
                cubit.removeFromWatchlist(_toItem());
              },
            ),
          );
        } else if (!cubit.toggleWatchlist(_toItem())) {
          showCustomSnackBar(
            context,
            message: l10n.alreadyWatchedCannotAddToWatchlist,
          );
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: primaryColor, width: 1),
        ),
        child: Icon(
          Symbols.bookmark,
          color: iconColor,
          fill: saved ? 1 : 0,
          weight: 300,
        ),
      ),
    );
  }
}
