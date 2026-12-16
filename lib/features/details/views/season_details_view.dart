import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/Widgets/details_scaffold.dart';
import 'package:movixapp/Widgets/media_poster.dart';
import 'package:movixapp/core/localization/locale_cubit.dart';
import 'package:movixapp/features/details/cubit/season_details_cubit.dart';
import 'package:movixapp/features/details/cubit/season_details_state.dart';
import 'package:movixapp/features/details/data/media_season.dart';
import 'package:movixapp/features/details/data/season_details.dart';
import 'package:movixapp/features/details/views/episode_details_view.dart';
import 'package:movixapp/features/details/widgets/season_details_skeleton.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class SeasonDetailsView extends StatelessWidget {
  final int tvId;
  final MediaSeason season;
  final SeasonDetailsCubit? cubit;

  const SeasonDetailsView({
    super.key,
    required this.tvId,
    required this.season,
    this.cubit,
  });

  @override
  Widget build(BuildContext context) {
    final child = BlocBuilder<SeasonDetailsCubit, SeasonDetailsState>(
      builder: (context, state) {
        return DetailsScaffold(
          title: season.name,
          loading: state.loading,
          loadingBody: const SeasonDetailsSkeleton(),
          error: state.error,
          onRetry: context.read<SeasonDetailsCubit>().retry,
          body: state.details == null
              ? null
              : _SeasonDetailsBody(details: state.details!, tvId: tvId),
        );
      },
    );

    if (cubit != null) {
      return BlocProvider<SeasonDetailsCubit>.value(
        value: cubit!,
        child: child,
      );
    }

    return BlocProvider<SeasonDetailsCubit>(
      create: (context) => SeasonDetailsCubit(
        tvId: tvId,
        seasonNumber: season.seasonNumber,
        languageCode: () => context.read<LocaleCubit>().state.languageCode,
      )..load(),
      child: child,
    );
  }
}

class _SeasonDetailsBody extends StatelessWidget {
  final SeasonDetails details;
  final int tvId;

  const _SeasonDetailsBody({required this.details, required this.tvId});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 125,
              child: MediaPoster(
                url: details.poster,
                placeholderIcon: Icons.movie_outlined,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    details.name,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (details.airDate?.isNotEmpty == true)
                    Text(details.airDate!),
                  const SizedBox(height: 8),
                  Text(
                    '${details.episodes.length} ${l10n.episodes}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (details.overview.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(details.overview, style: theme.textTheme.bodyMedium),
        ],
        const SizedBox(height: 24),
        Text(
          l10n.episodes,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        if (details.episodes.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(child: Text(l10n.noEpisodes)),
          )
        else
          ...details.episodes.map(
            (episode) => _EpisodeCard(
              episode: episode,
              seasonNumber: details.seasonNumber,
              tvId: tvId,
            ),
          ),
      ],
    );
  }
}

class _EpisodeCard extends StatelessWidget {
  final SeasonEpisode episode;
  final int seasonNumber;
  final int tvId;

  const _EpisodeCard({
    required this.episode,
    required this.seasonNumber,
    required this.tvId,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => EpisodeDetailsView(
                episode: episode,
                tvId: tvId,
                seasonNumber: seasonNumber,
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 116,
                child: MediaPoster(
                  url: episode.still,
                  aspectRatio: 16 / 9,
                  radius: 10,
                  placeholderIcon: Icons.play_circle_outline,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${episode.episodeNumber}. ${episode.name}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    if (episode.airDate?.isNotEmpty == true)
                      Text(
                        episode.airDate!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    if (episode.overview.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        episode.overview,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
