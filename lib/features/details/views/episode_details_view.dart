import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/Widgets/details_scaffold.dart';
import 'package:movixapp/core/localization/locale_cubit.dart';
import 'package:movixapp/features/details/cubit/episode_details_cubit.dart';
import 'package:movixapp/features/details/cubit/episode_details_state.dart';
import 'package:movixapp/features/details/data/episode_details.dart';
import 'package:movixapp/features/details/data/season_details.dart';
import 'package:movixapp/features/details/widgets/episode_details_skeleton.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class EpisodeDetailsView extends StatelessWidget {
  final SeasonEpisode episode;
  final int seasonNumber;
  final int tvId;
  final EpisodeDetailsCubit? cubit;

  const EpisodeDetailsView({
    super.key,
    required this.episode,
    required this.seasonNumber,
    required this.tvId,
    this.cubit,
  });

  @override
  Widget build(BuildContext context) {
    final child = BlocBuilder<EpisodeDetailsCubit, EpisodeDetailsState>(
      builder: (context, state) {
        return DetailsScaffold(
          title: state.details?.name ?? episode.name,
          loading: state.loading,
          loadingBody: const EpisodeDetailsSkeleton(),
          error: state.error,
          onRetry: context.read<EpisodeDetailsCubit>().retry,
          body: state.details == null
              ? null
              : _EpisodeDetailsBody(
                  details: state.details!,
                  seasonNumber: seasonNumber,
                  episodeNumber: episode.episodeNumber,
                ),
        );
      },
    );

    if (cubit != null) {
      return BlocProvider<EpisodeDetailsCubit>.value(
        value: cubit!,
        child: child,
      );
    }

    return BlocProvider<EpisodeDetailsCubit>(
      create: (context) => EpisodeDetailsCubit(
        tvId: tvId,
        seasonNumber: seasonNumber,
        episodeNumber: episode.episodeNumber,
        languageCode: () => context.read<LocaleCubit>().state.languageCode,
      )..load(),
      child: child,
    );
  }
}

class _EpisodeDetailsBody extends StatelessWidget {
  final EpisodeDetails details;
  final int seasonNumber;
  final int episodeNumber;

  const _EpisodeDetailsBody({
    required this.details,
    required this.seasonNumber,
    required this.episodeNumber,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _EpisodeHero(details: details),
              const SizedBox(height: 24),
              Text(
                details.name,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _InfoChip(
                    icon: Icons.tv_outlined,
                    label: '${l10n.season} $seasonNumber',
                  ),
                  _InfoChip(
                    icon: Icons.play_circle_outline,
                    label: '${l10n.episode} $episodeNumber',
                  ),
                  if (details.runtime != null)
                    _InfoChip(
                      icon: Icons.schedule_outlined,
                      label: '${details.runtime} ${l10n.minutes}',
                    ),
                  if (details.rating > 0)
                    _InfoChip(
                      icon: Icons.star_rounded,
                      label: details.rating.toStringAsFixed(1),
                    ),
                  if (details.airDate?.isNotEmpty == true)
                    _InfoChip(
                      icon: Icons.calendar_today_outlined,
                      label: details.airDate!,
                    ),
                ],
              ),
              const SizedBox(height: 28),
              _SectionTitle(title: l10n.overview),
              const SizedBox(height: 10),
              Text(
                details.overview.isNotEmpty
                    ? details.overview
                    : l10n.noOverviewAvailable,
                style: theme.textTheme.bodyLarge?.copyWith(
                  height: 1.7,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (details.guestStars.isNotEmpty) ...[
                const SizedBox(height: 30),
                _PeopleSection(
                  title: l10n.guestStars,
                  people: details.guestStars,
                  showCharacter: true,
                ),
              ],
              if (details.cast.isNotEmpty) ...[
                const SizedBox(height: 30),
                _PeopleSection(
                  title: l10n.cast,
                  people: details.cast,
                  showCharacter: true,
                ),
              ],
              if (details.crew.isNotEmpty) ...[
                const SizedBox(height: 30),
                _PeopleSection(
                  title: l10n.crew,
                  people: details.crew,
                  showCharacter: false,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _EpisodeHero extends StatelessWidget {
  final EpisodeDetails details;

  const _EpisodeHero({required this.details});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (details.still?.isNotEmpty == true)
              Image.network(
                details.still!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _placeholder(theme),
              )
            else
              _placeholder(theme),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.65),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Row(
                children: [
                  const Icon(
                    Icons.play_circle_fill_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      details.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder(ThemeData theme) {
    return ColoredBox(
      color: theme.colorScheme.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.play_circle_outline,
          size: 56,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: theme.colorScheme.primary),
          const SizedBox(width: 7),
          Text(label, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      title,
      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
    );
  }
}

class _PeopleSection extends StatelessWidget {
  final String title;
  final List<EpisodeCreditPerson> people;
  final bool showCharacter;

  const _PeopleSection({
    required this.title,
    required this.people,
    required this.showCharacter,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title: title),
        const SizedBox(height: 14),
        SizedBox(
          height: 190,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: people.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              return _PersonCard(
                person: people[index],
                showCharacter: showCharacter,
              );
            },
          ),
        ),
      ],
    );
  }
}

class _PersonCard extends StatelessWidget {
  final EpisodeCreditPerson person;
  final bool showCharacter;

  const _PersonCard({required this.person, required this.showCharacter});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: 116,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 116,
              height: 116,
              child: person.profile?.isNotEmpty == true
                  ? Image.network(
                      person.profile!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _personPlaceholder(theme),
                    )
                  : _personPlaceholder(theme),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            person.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          if (showCharacter && person.character?.isNotEmpty == true)
            Text(
              person.character!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          if (!showCharacter && person.job?.isNotEmpty == true)
            Text(
              person.job!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }

  Widget _personPlaceholder(ThemeData theme) {
    return ColoredBox(
      color: theme.colorScheme.surfaceContainerHighest,
      child: Icon(
        Icons.person_outline,
        size: 42,
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
