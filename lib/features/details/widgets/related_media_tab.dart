import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/core/network/app_exception_localizer.dart';
import 'package:movixapp/core/network/tmdb_config.dart';
import 'package:movixapp/features/details/cubit/related_media_cubit.dart';
import 'package:movixapp/features/details/cubit/related_media_state.dart';
import 'package:movixapp/features/details/data/media_season.dart';
import 'package:movixapp/features/details/views/season_details_view.dart';
import 'package:movixapp/features/home/widgets/media_card.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class RelatedMediaTab extends StatelessWidget {
  final bool isTv;
  final int tvId;

  const RelatedMediaTab({super.key, required this.isTv, required this.tvId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RelatedMediaCubit, RelatedMediaState>(
      builder: (context, state) {
        if (state.loading) {
          return const _RelatedLoading();
        }

        if (state.error != null) {
          return _RelatedError(
            message: AppExceptionLocalizer.getMessage(
              AppLocalizations.of(context)!,
              state.error!,
            ),
            onRetry: context.read<RelatedMediaCubit>().retry,
          );
        }

        if (!state.hasLoaded) {
          return const SizedBox.shrink();
        }

        if (state.isEmpty) {
          return _RelatedEmpty(isTv: isTv);
        }

        final itemCount = isTv
            ? state.data.seasons.length
            : state.data.movies.length;

        return LayoutBuilder(
          builder: (context, constraints) {
            const spacing = 14.0;

            // Two columns on phones, more columns on wider screens.
            final crossAxisCount = (constraints.maxWidth / 170).floor().clamp(
              2,
              5,
            );

            final itemWidth =
                (constraints.maxWidth - (crossAxisCount - 1) * spacing) /
                crossAxisCount;

            // Poster + title + metadata + spacing.
            final itemHeight = itemWidth * 1.5 + 66;

            debugPrint(
              'Related Grid: '
              'width=${constraints.maxWidth}, '
              'columns=$crossAxisCount, '
              'itemWidth=$itemWidth, '
              'itemHeight=$itemHeight',
            );

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: itemCount,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: spacing,
                mainAxisSpacing: 20,
                mainAxisExtent: itemHeight,
              ),
              itemBuilder: (context, index) {
                if (isTv) {
                  return SeasonCard(
                    tvId: tvId,
                    season: state.data.seasons[index],
                  );
                }

                return MediaCard(
                  item: state.data.movies[index],
                  width: itemWidth,
                );
              },
            );
          },
        );
      },
    );
  }
}

class SeasonCard extends StatelessWidget {
  final MediaSeason season;
  final int tvId;

  const SeasonCard({super.key, required this.tvId, required this.season});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final posterUrl = season.poster == null
        ? null
        : TmdbConfig.posterUrl(season.poster!, size: 'w500');

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SeasonDetailsView(tvId: tvId, season: season),
          ),
        );
      },

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: 2 / 3,
              child: posterUrl == null
                  ? const _PosterPlaceholder()
                  : Image.network(
                      posterUrl,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const _PosterPlaceholder(),
                    ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            season.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            softWrap: true,
            textDirection: Directionality.of(context),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            season.airDate?.isNotEmpty == true
                ? season.airDate!.substring(0, 4)
                : '${season.episodeCount} episodes',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            softWrap: false,
            textDirection: Directionality.of(context),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _RelatedLoading extends StatelessWidget {
  const _RelatedLoading();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: 4,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 20,
        childAspectRatio: 0.58,
      ),
      itemBuilder: (_, _) => const _RelatedSkeletonCard(),
    );
  }
}

class _RelatedSkeletonCard extends StatelessWidget {
  const _RelatedSkeletonCard();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: 2 / 3,
              child: ColoredBox(color: color),
            ),
          ),
        ),
        const SizedBox(height: 9),
        Container(
          height: 12,
          width: double.infinity,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(height: 7),
        Container(
          height: 10,
          width: 55,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
      ],
    );
  }
}

class _PosterPlaceholder extends StatelessWidget {
  const _PosterPlaceholder();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ColoredBox(
      color: theme.colorScheme.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.movie_outlined,
          size: 36,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _RelatedEmpty extends StatelessWidget {
  final bool isTv;

  const _RelatedEmpty({required this.isTv});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return SizedBox(
      height: 180,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.movie_filter_outlined,
                size: 42,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              Text(
                isTv ? l10n.noRelatedTvShows : l10n.noRelatedMovies,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RelatedError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _RelatedError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return SizedBox(
      height: 220,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.cloud_off_outlined,
                size: 40,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: Text(l10n.retry),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
