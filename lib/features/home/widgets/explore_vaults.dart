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

class ExploreVaults extends StatelessWidget {
  const ExploreVaults({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CountsCubit, CountsState>(
      builder: (context, state) {
        return switch (state) {
          CountsInitial() || CountsLoading() => _buildVaults(
            context,
            const ExploreSkeleton(),
            const ExploreSkeleton(),
            const ExploreSkeleton(),
          ),
          CountsLoaded(:final movies, :final tvShows, :final actors) =>
            _buildVaults(
              context,
              Text(
                '${CountFormat.vault(movies)} items',
                style: const TextStyle(color: AppColors.tertiary, fontSize: 12),
              ),
              Text(
                '${CountFormat.vault(tvShows)} items',
                style: const TextStyle(color: AppColors.tertiary, fontSize: 12),
              ),
              Text(
                '${CountFormat.vault(actors)} items',
                style: const TextStyle(color: AppColors.tertiary, fontSize: 12),
              ),
            ),
          CountsFailure() => _buildVaults(
            context,
            const Text(
              'Error',
              style: TextStyle(color: AppColors.error, fontSize: 12),
            ),
            const Text(
              'Error',
              style: TextStyle(color: AppColors.error, fontSize: 12),
            ),
            const Text(
              'Error',
              style: TextStyle(color: AppColors.error, fontSize: 12),
            ),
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
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Explore Vaults',
          style: TextStyle(
            color: Colors.white,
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
                Symbols.movie,
                'Movies',
                moviesText,
                onTap: () => open(context, 'Movies', 'movie'),
              ),
              const SizedBox(width: 12),
              vaultCard(
                Symbols.tv,
                'Tv Shows',
                tvText,
                onTap: () => open(context, 'Tv Shows', 'tv'),
              ),
              const SizedBox(width: 12),
              vaultCard(
                Symbols.person,
                'Actors',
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
    IconData icon,
    String name,
    Widget items, {
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 160,
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: AppColors.quaternary,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.subtleBorder),
        ),
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.cardSurface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: AppColors.primary, size: 26),
            ),
            const SizedBox(height: 12),
            Text(
              name,
              style: const TextStyle(
                color: Colors.white,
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
