
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/core/utils/count_format.dart';
import 'package:movixapp/features/home/cubit/count_cubit.dart';
import 'package:movixapp/features/home/cubit/count_state.dart';
import 'package:movixapp/features/home/screens/catalog_view.dart';
import 'package:movixapp/features/actors/screens/actors_catalog_screen.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/features/home/widgets/explore_skeleton.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class ExploreVaults extends StatelessWidget {
  const ExploreVaults({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final countColor = isDark
        ? AppColors.tertiary
        : LightColors.tertiary;

    return BlocBuilder<CountsCubit, CountsState>(
      builder: (context, state) {
        return switch (state) {
          CountsInitial() || CountsLoading() => _buildVaults(
            context,
            const ExploreSkeleton(),
            const ExploreSkeleton(),
            const ExploreSkeleton(),
            l10n,
          ),
          CountsLoaded(:final movies, :final tvShows, :final actors) =>
            _buildVaults(
              context,
              Text(
                l10n.itemsCount(CountFormat.vault(movies)),
                style: TextStyle(color: countColor, fontSize: 12),
              ),
              Text(
                l10n.itemsCount(CountFormat.vault(tvShows)),
                style: TextStyle(color: countColor, fontSize: 12),
              ),
              Text(
                l10n.itemsCount(CountFormat.vault(actors)),
                style: TextStyle(color: countColor, fontSize: 12),
              ),
              l10n,
            ),
          CountsFailure() => _buildVaults(
            context,
            Text(
              l10n.genericError,
              style: const TextStyle(color: AppColors.error, fontSize: 12),
            ),
            Text(
              l10n.genericError,
              style: const TextStyle(color: AppColors.error, fontSize: 12),
            ),
            Text(
              l10n.genericError,
              style: const TextStyle(color: AppColors.error, fontSize: 12),
            ),
            l10n,
          ),
        };
      },
    );
  }

  Widget _buildVaults(
    BuildContext context,
    Widget moviesText,
    Widget tvText,
    Widget actorsText,
    AppLocalizations l10n,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final titleColor = isDark
        ? AppColors.secondary
        : LightColors.secondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.exploreVaults,
          style: TextStyle(
            color: titleColor,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              vaultCard(
                context,
                Symbols.movie,
                l10n.movies,
                moviesText,
                onTap: () => open(context, l10n.movies, 'movie'),
              ),
              const SizedBox(width: 12),
              vaultCard(
                context,
                Symbols.tv,
                l10n.tvShows,
                tvText,
                onTap: () => open(context, l10n.tvShows, 'tv'),
              ),
              const SizedBox(width: 12),
              vaultCard(
                context,
                Symbols.person,
                l10n.actors,
                actorsText,
                onTap: () => openActors(context),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void open(BuildContext context, String title, String type) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CatalogView(title: title, type: type),
      ),
    );
  }

  void openActors(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ActorsCatalogScreen()),
    );
  }

  Widget vaultCard(
    BuildContext context,
    IconData icon,
    String name,
    Widget items, {
    VoidCallback? onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final primaryColor = Theme.of(context).colorScheme.primary;

    final cardBackground = isDark
        ? AppColors.quaternary
        : LightColors.background;

    final iconBackground = isDark
        ? AppColors.cardSurface
        : LightColors.inputSurface;

    final borderColor = isDark
        ? AppColors.subtleBorder
        : LightColors.border;

    final textColor = isDark
        ? AppColors.secondary
        : LightColors.secondary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 160,
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: cardBackground,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: iconBackground,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: primaryColor, size: 26),
            ),
            const SizedBox(height: 12),
            Text(
              name,
              style: TextStyle(
                color: textColor,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            items,
          ],
        ),
      ),
    );
  }
}
