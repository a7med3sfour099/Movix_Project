import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/Widgets/custom_text.dart';
import 'package:movixapp/core/bottom_bar.dart';
import 'package:movixapp/core/services/auth_service.dart';
import 'package:movixapp/features/auth/widgets/custom_auth_appbar.dart';
import 'package:movixapp/features/library/cubit/library_cubit.dart';
import 'package:movixapp/features/library/data/library_filter.dart';
import 'package:movixapp/features/profile/Widgets/profile_section.dart';
import 'package:movixapp/features/profile/Widgets/profile_stats_card.dart';
import 'package:movixapp/l10n/app_localizations.dart';
import '../cubit/profile_cubit.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, this.displayName});

  final String? displayName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;

    final currentUser = displayName == null
        ? authService.value.currentUser
        : null;

    final libraryState = context.watch<LibraryCubit>().state;

    final watchlistMovies = libraryState.watchlist
        .where((i) => i.type != 'tv')
        .length
        .toString();

    final watchlistTv = libraryState.watchlist
        .where((i) => i.type == 'tv')
        .length
        .toString();

    final favoriteMovies = libraryState.favorites
        .where((i) => i.type != 'tv')
        .length
        .toString();

    final favoriteTv = libraryState.favorites
        .where((i) => i.type == 'tv')
        .length
        .toString();

    final watchedMovies = libraryState.history
        .where((i) => i.type != 'tv')
        .length
        .toString();

    final watchedTv = libraryState.history
        .where((i) => i.type == 'tv')
        .length
        .toString();

    // Opens Library on the right tab with the Movies / TV filter applied.
    void openLibrary(LibraryTab tab, MediaFilter filter) {
      BottomBar.open(context, 2, libraryTab: tab, libraryFilter: filter);
    }

    return Scaffold(
      backgroundColor: colors.surface,
      bottomNavigationBar: const BottomBar(),
      appBar: CustomAppbar(title: l10n.profile, back: false),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(15),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Center(
              child: BlocBuilder<ProfileCubit, String>(
                builder: (context, imagePath) {
                  return InkWell(
                    onTap: () {
                      context.read<ProfileCubit>().changeImage();
                    },
                    customBorder: const CircleBorder(),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 124,
                          height: 124,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: colors.primary.withValues(alpha: 0.09),
                          ),
                        ),
                        Container(
                          width: 114,
                          height: 114,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: colors.primary,
                          ),
                        ),
                        Container(
                          width: 109,
                          height: 109,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: colors.surface,
                          ),
                        ),
                        Container(
                          width: 106,
                          height: 106,
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                          ),
                          child: ClipOval(
                            child: imagePath == ''
                                ? Icon(
                                    Icons.person,
                                    color: colors.primary,
                                    size: 70,
                                  )
                                : Image.file(
                                    File(imagePath),
                                    fit: BoxFit.cover,
                                  ),
                          ),
                        ),
                        PositionedDirectional(
                          bottom: 5,
                          end: 5,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colors.surfaceContainerHighest,
                              border: Border.all(
                                color: colors.primary,
                                width: 1,
                              ),
                            ),
                            child: Icon(
                              Symbols.photo_camera,
                              size: 18,
                              color: colors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const Gap(12),
            CustomText(
              text: displayName ?? currentUser?.displayName ?? l10n.user,
              weight: FontWeight.bold,
            ),
            const Gap(15),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Column(
                children: [
                  ProfileSection(
                    title: l10n.watchedHistory,
                    cards: [
                      ProfileStatCard(
                        title: l10n.totalWatchedMovies,
                        icon: Icons.movie_outlined,
                        count: watchedMovies,
                        subtitle: l10n.movies,
                        onTap: () =>
                            openLibrary(LibraryTab.history, MediaFilter.movies),
                      ),
                      const Gap(12),
                      ProfileStatCard(
                        title: l10n.totalWatchedTvShows,
                        icon: Icons.tv_outlined,
                        count: watchedTv,
                        subtitle: l10n.series,
                        onTap: () =>
                            openLibrary(LibraryTab.history, MediaFilter.tv),
                      ),
                    ],
                  ),
                  const Gap(12),
                  ProfileSection(
                    title: l10n.watchlist,
                    cards: [
                      ProfileStatCard(
                        title: l10n.moviesInWatchlist,
                        icon: Icons.bookmark_border,
                        count: watchlistMovies,
                        subtitle: l10n.saved,
                        onTap: () => openLibrary(
                          LibraryTab.watchlist,
                          MediaFilter.movies,
                        ),
                      ),
                      const Gap(12),
                      ProfileStatCard(
                        title: l10n.tvShowsInWatchlist,
                        icon: Icons.bookmark_border,
                        count: watchlistTv,
                        subtitle: l10n.saved,
                        onTap: () =>
                            openLibrary(LibraryTab.watchlist, MediaFilter.tv),
                      ),
                    ],
                  ),
                  const Gap(12),
                  ProfileSection(
                    title: l10n.allTimeFavorites,
                    cards: [
                      ProfileStatCard(
                        title: l10n.favoriteMovies,
                        icon: Icons.favorite,
                        count: favoriteMovies,
                        subtitle: l10n.curated,
                        onTap: () => openLibrary(
                          LibraryTab.favorites,
                          MediaFilter.movies,
                        ),
                      ),
                      const Gap(12),
                      ProfileStatCard(
                        title: l10n.favoriteTvShows,
                        icon: Icons.favorite,
                        count: favoriteTv,
                        subtitle: l10n.curated,
                        onTap: () =>
                            openLibrary(LibraryTab.favorites, MediaFilter.tv),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
