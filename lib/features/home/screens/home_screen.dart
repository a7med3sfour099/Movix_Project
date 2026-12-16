import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/core/constants/api_endpoints.dart';
import 'package:movixapp/core/data/media_repository.dart';
import 'package:movixapp/features/actors/data/actor_sort.dart';
import 'package:movixapp/features/home/cubit/count_cubit.dart';
import 'package:movixapp/l10n/app_localizations.dart';
import '../../profile/cubit/profile_cubit.dart';
import '../cubit/home_tab_cubit.dart';
import '../widgets/home_header.dart';
import '../widgets/home_tabs.dart';
import '../widgets/search_bar_field.dart';
import '../widgets/hero_section.dart';
import '../widgets/explore_vaults.dart';
import '../widgets/section_container.dart';
import 'package:movixapp/core/bottom_bar.dart';
import 'package:movixapp/features/search/data/search_filters.dart';
import 'package:movixapp/features/actors/screens/actors_catalog_screen.dart';
import 'package:movixapp/features/actors/widgets/actor_section.dart';
import 'package:movixapp/features/home/screens/media_list_screen.dart';
import 'package:movixapp/features/settings/views/settings_view.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:movixapp/features/library/cubit/library_cubit.dart';
import 'package:movixapp/features/library/cubit/library_state.dart';
import 'package:movixapp/features/recommendations/cubit/recommendation_cubit.dart';
import 'package:movixapp/features/recommendations/widgets/recommendation_section.dart';

typedef HomeScreenContentBuilder =
    Widget Function(BuildContext context, int tab, AppLocalizations l10n);

class HomeScreen extends StatelessWidget {
  final CountFetcher? countFetcher;
  final HomeScreenContentBuilder? contentBuilder;
  final Widget? bottomNavigationBar;

  const HomeScreen({
    super.key,
    this.countFetcher,
    this.contentBuilder,
    this.bottomNavigationBar,
  });

  String _sectionTitle(AppLocalizations l10n, _HomeSectionTitle title) {
    return switch (title) {
      _HomeSectionTitle.trendingToday => l10n.trendingToday,
      _HomeSectionTitle.trendingThisWeek => l10n.trendingThisWeek,
      _HomeSectionTitle.discover => l10n.discover,
      _HomeSectionTitle.topMovies => l10n.topMovies,
      _HomeSectionTitle.topTvShows => l10n.topTvShows,
      _HomeSectionTitle.popularMovies => l10n.popularMovies,
      _HomeSectionTitle.popularTvShows => l10n.popularTvShows,
      _HomeSectionTitle.nowPlaying => l10n.nowPlaying,
      _HomeSectionTitle.upcoming => l10n.upcoming,
      _HomeSectionTitle.onTheAir => l10n.onTheAir,
      _HomeSectionTitle.airingToday => l10n.airingToday,
      _HomeSectionTitle.popularActors => l10n.popularActors,
    };
  }

  String _searchHint(AppLocalizations l10n, int selectedTab) {
    return switch (selectedTab) {
      1 => l10n.searchMoviesHint,
      2 => l10n.searchTvShowsHint,
      3 => l10n.searchActorsHint,
      _ => l10n.searchAllHint,
    };
  }

  void _openList(
    BuildContext context,
    String title,
    String path, {
    String type = 'movie',
    bool upcoming = false,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MediaListScreen(
          title: title,
          path: path,
          type: type,
          upcoming: upcoming,
        ),
      ),
    );
  }

  static const _allSections = [
    _SectionDef(
      _HomeSectionTitle.trendingToday,
      ApiEndpoints.trendingAllDay,
      'movie',
    ),
    _SectionDef(
      _HomeSectionTitle.trendingThisWeek,
      ApiEndpoints.trendingAllWeek,
      'movie',
    ),
    _SectionDef(
      _HomeSectionTitle.discover,
      ApiEndpoints.discoverMovies,
      'movie',
    ),
    _SectionDef(
      _HomeSectionTitle.topMovies,
      ApiEndpoints.topRatedMovies,
      'movie',
    ),
    _SectionDef(
      _HomeSectionTitle.topTvShows,
      ApiEndpoints.topRatedTvShows,
      'tv',
    ),
    _SectionDef(
      _HomeSectionTitle.popularMovies,
      ApiEndpoints.popularMovies,
      'movie',
    ),
    _SectionDef(
      _HomeSectionTitle.popularTvShows,
      ApiEndpoints.popularTvShows,
      'tv',
    ),
    _SectionDef(
      _HomeSectionTitle.nowPlaying,
      ApiEndpoints.nowPlayingMovies,
      'movie',
    ),
    _SectionDef(
      _HomeSectionTitle.upcoming,
      ApiEndpoints.upcomingMovies,
      'movie',
      upcoming: true,
    ),
  ];

  static const _movieSections = [
    _SectionDef(
      _HomeSectionTitle.trendingToday,
      ApiEndpoints.trendingAllDay,
      'movie',
    ),
    _SectionDef(
      _HomeSectionTitle.trendingThisWeek,
      ApiEndpoints.trendingAllWeek,
      'movie',
    ),
    _SectionDef(
      _HomeSectionTitle.discover,
      ApiEndpoints.discoverMovies,
      'movie',
    ),
    _SectionDef(
      _HomeSectionTitle.topMovies,
      ApiEndpoints.topRatedMovies,
      'movie',
    ),
    _SectionDef(
      _HomeSectionTitle.popularMovies,
      ApiEndpoints.popularMovies,
      'movie',
    ),
    _SectionDef(
      _HomeSectionTitle.nowPlaying,
      ApiEndpoints.nowPlayingMovies,
      'movie',
    ),
    _SectionDef(
      _HomeSectionTitle.upcoming,
      ApiEndpoints.upcomingMovies,
      'movie',
      upcoming: true,
    ),
  ];

  static const _tvSections = [
    _SectionDef(
      _HomeSectionTitle.trendingToday,
      ApiEndpoints.trendingTvDay,
      'tv',
    ),
    _SectionDef(
      _HomeSectionTitle.trendingThisWeek,
      ApiEndpoints.trendingTvWeek,
      'tv',
    ),
    _SectionDef(
      _HomeSectionTitle.topTvShows,
      ApiEndpoints.topRatedTvShows,
      'tv',
    ),
    _SectionDef(
      _HomeSectionTitle.popularTvShows,
      ApiEndpoints.popularTvShows,
      'tv',
    ),
    _SectionDef(_HomeSectionTitle.onTheAir, ApiEndpoints.onTheAirTvShows, 'tv'),
    _SectionDef(
      _HomeSectionTitle.airingToday,
      ApiEndpoints.airingTodayTvShows,
      'tv',
    ),
  ];

  static const _actorSections = [
    _SectionDef(
      _HomeSectionTitle.popularActors,
      ApiEndpoints.popularActors,
      'person',
    ),
    _SectionDef(
      _HomeSectionTitle.trendingToday,
      ApiEndpoints.trendingActorsDay,
      'person',
    ),
    _SectionDef(
      _HomeSectionTitle.trendingThisWeek,
      ApiEndpoints.trendingActorsWeek,
      'person',
    ),
  ];

  void _openActors(BuildContext context, String title, String path) {
    final sort = ActorSort.values.firstWhere((s) => s.path == path);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ActorsCatalogScreen(title: title, initialSort: sort),
      ),
    );
  }

  /// Everything under the tabs. Tabs: 0 All, 1 Movies, 2 TV Shows, 3 Actors.
  Widget _content(BuildContext context, int tab, AppLocalizations l10n) {
    if (tab == 3) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final s in _actorSections) ...[
            ActorSection(
              key: ValueKey('actors-${s.title.name}'),
              title: _sectionTitle(l10n, s.title),
              path: s.path,
              onSeeMore: () =>
                  _openActors(context, _sectionTitle(l10n, s.title), s.path),
            ),
            const SizedBox(height: 24),
          ],
        ],
      );
    }

    final sections = switch (tab) {
      1 => _movieSections,
      2 => _tvSections,
      _ => _allSections,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (tab == 0) ...[const HeroSection(), const SizedBox(height: 24)],
        if (tab == 0) ...[const ExploreVaults(), const SizedBox(height: 24)],
        if (tab == 0) ...[
          const RecommendationSection(),
          const SizedBox(height: 24),
        ],
        for (final s in sections) ...[
          SectionContainer(
            key: ValueKey('$tab-${s.title.name}'),
            title: _sectionTitle(l10n, s.title),
            upcoming: s.upcoming,
            fetch: s.upcoming
                ? MediaRepository.instance.getUpcoming
                : () => MediaRepository.instance.getList(
                    s.path,
                    s.type,
                    pages: 1,
                  ),
            onSeeMore: () => _openList(
              context,
              _sectionTitle(l10n, s.title),
              s.path,
              type: s.type,
              upcoming: s.upcoming,
            ),
          ),
          const SizedBox(height: 24),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocListener<LibraryCubit, LibraryState>(
      listenWhen: (previous, current) {
        return !listEquals(previous.favorites, current.favorites) ||
            !listEquals(previous.watchlist, current.watchlist) ||
            !listEquals(previous.history, current.history);
      },
      listener: (context, library) {
        final user = FirebaseAuth.instance.currentUser;
        if (user == null || user.isAnonymous) {
          context.read<RecommendationCubit>().clear();
          return;
        }
        context.read<RecommendationCubit>().loadRecommendations(
          favorites: library.favorites,
          watchlist: library.watchlist,
          history: library.history,
        );
      },
      child: BlocProvider(
        create: (_) => CountsCubit(fetchCount: countFetcher)..loadCounts(),
        child: Scaffold(
          bottomNavigationBar: bottomNavigationBar ?? const BottomBar(),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BlocBuilder<ProfileCubit, String>(
                    builder: (context, imagePath) {
                      return HomeHeader(
                        imagePath: imagePath,
                        onCalendarTap: () {
                          final isGuest =
                              FirebaseAuth.instance.currentUser?.isAnonymous ??
                              false;

                          if (isGuest) {
                            Navigator.pushNamed(context, '/guest-mode-error');
                            return;
                          }

                          Navigator.pushNamed(context, '/calendar');
                        },
                        onSettingsTap: () {
                          final isGuest =
                              FirebaseAuth.instance.currentUser?.isAnonymous ??
                              false;

                          if (isGuest) {
                            Navigator.pushNamed(context, '/guest-mode-error');
                            return;
                          }

                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => SettingsView()),
                          );
                        },
                        onProfileTap: () {
                          BottomBar.open(context, 3);
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  BlocBuilder<HomeTabCubit, int>(
                    builder: (context, selectedTab) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomSearchBar(
                            hint: _searchHint(l10n, selectedTab),
                            readOnly: true,
                            onChanged: (_) {},
                            onSubmitted: (_) {},
                            onTap: () => BottomBar.open(
                              context,
                              1,
                              searchType: switch (selectedTab) {
                                1 => SearchType.movies,
                                2 => SearchType.tv,
                                _ => SearchType.all,
                              },
                            ),
                          ),
                          const SizedBox(height: 16),
                          HomeTabs(
                            tabs: [
                              l10n.all,
                              l10n.movies,
                              l10n.tvShows,
                              l10n.actors,
                            ],
                            selectedIndex: selectedTab,
                            onTap: (index) {
                              context.read<HomeTabCubit>().selectTab(index);
                            },
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  BlocBuilder<HomeTabCubit, int>(
                    builder: (context, selectedTab) {
                      return contentBuilder?.call(context, selectedTab, l10n) ??
                          _content(context, selectedTab, l10n);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum _HomeSectionTitle {
  trendingToday,
  trendingThisWeek,
  discover,
  topMovies,
  topTvShows,
  popularMovies,
  popularTvShows,
  nowPlaying,
  upcoming,
  onTheAir,
  airingToday,
  popularActors,
}

class _SectionDef {
  final _HomeSectionTitle title;
  final String path;
  final String type;
  final bool upcoming;

  const _SectionDef(this.title, this.path, this.type, {this.upcoming = false});
}
