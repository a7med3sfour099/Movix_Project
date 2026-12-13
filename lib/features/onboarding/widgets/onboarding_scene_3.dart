import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/core/services/genres_service.dart';
import 'package:movixapp/features/details/data/media_details.dart';
import 'package:movixapp/features/onboarding/data/onboarding_data.dart';
import 'package:movixapp/features/onboarding/widgets/onboarding_parts.dart';
import 'package:movixapp/l10n/app_localizations.dart';

/// Page 3: "About the film" with the story, the cast and the tabs.
class OnboardingScene3 extends StatelessWidget {
  final OnboardingData? data;

  const OnboardingScene3({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final movie = data?.featured;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        fit: StackFit.expand,
        children: [
          PosterImage(url: movie?.backdrop, radius: 0),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.2),
                  AppColors.background.withValues(alpha: 0.96),
                ],
                stops: const [0.0, 0.85],
              ),
            ),
          ),
          if (movie != null)
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _header(context, movie),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, c) {
                        // Scales the card down on small screens.
                        return FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.bottomStart,
                          child: SizedBox(
                            width: c.maxWidth,
                            child: _aboutCard(context, movie),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context, MediaDetails movie) {
    final l10n = AppLocalizations.of(context)!;

    final genre = movie.id == 0
        ? GenresService.instance.nameFor('movie', 878) ??
              l10n.scienceFictionGenre
        : (movie.genres.isNotEmpty ? movie.genres.first : null);

    final hours = movie.runtimeMinutes ~/ 60;
    final minutes = movie.runtimeMinutes % 60;

    final runtime = movie.isTv
        ? (movie.numberOfSeasons > 0
              ? '${movie.numberOfSeasons} ${movie.numberOfSeasons == 1 ? l10n.season : l10n.seasons}'
              : '')
        : movie.runtimeMinutes <= 0
        ? ''
        : hours == 0
        ? '$minutes${l10n.minutes}'
        : minutes == 0
        ? '$hours${l10n.hours}'
        : '$hours${l10n.hours} $minutes${l10n.minutes}';
    final meta = [
      movie.year,
      if (genre != null && genre.isNotEmpty) genre,
      runtime,
    ].where((value) => value.isNotEmpty).join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.aboutTheFilm,
          style: TextStyle(
            fontFamily: 'JakartaSans',
            color: AppColors.primary,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          movie.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: 'JakartaSans',
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Text(
              meta,
              style: TextStyle(
                fontFamily: 'JakartaSans',
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 11,
              ),
            ),
            const SizedBox(width: 10),
            const Icon(Symbols.star, size: 13, color: AppColors.primary),
            const SizedBox(width: 3),
            Text(
              movie.rating,
              style: const TextStyle(
                fontFamily: 'JakartaSans',
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _aboutCard(BuildContext context, MediaDetails movie) {
    final l10n = AppLocalizations.of(context)!;
    final cast = movie.cast.isEmpty ? null : movie.cast.first;

    final overview = movie.id == 0
        ? l10n.onboardingFeaturedOverview
        : movie.overview;

    return GlassCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.about,
                  style: TextStyle(
                    fontFamily: 'JakartaSans',
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Icon(
                Symbols.auto_awesome,
                color: AppColors.primary.withValues(alpha: 0.8),
                size: 20,
              ),
            ],
          ),
          if (overview.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              overview,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'JakartaSans',
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ],
          if (cast != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 32,
                    height: 32,
                    child: PosterImage(url: cast.image, radius: 16),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cast.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'JakartaSans',
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (cast.character.isNotEmpty)
                          Text(
                            l10n.asCharacter(cast.character),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'JakartaSans',
                              color: Colors.white.withValues(alpha: 0.55),
                              fontSize: 10,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Text(
                    l10n.fullCast,
                    style: TextStyle(
                      fontFamily: 'JakartaSans',
                      color: AppColors.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 3),
                  const Icon(
                    Symbols.north_east,
                    size: 12,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              _Tab(label: l10n.cast, selected: true),
              const SizedBox(width: 8),
              _Tab(label: l10n.ratings),
              const SizedBox(width: 8),
              _Tab(label: l10n.details),
            ],
          ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final String label;
  final bool selected;

  const _Tab({required this.label, this.selected = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: selected
            ? AppColors.primary.withValues(alpha: 0.15)
            : Colors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: selected
              ? AppColors.primary
              : Colors.white.withValues(alpha: 0.25),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: 'JakartaSans',
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
