import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/features/auth/widgets/custom_auth_appbar.dart';
import 'package:movixapp/features/home/widgets/media_card_grid.dart';
import 'package:movixapp/features/recommendations/cubit/recommendation_cubit.dart';
import 'package:movixapp/features/recommendations/cubit/recommendation_state.dart';
import 'package:movixapp/features/recommendations/widgets/recommendation_grid_skeleton.dart';

class Recommendationsview extends StatelessWidget {
  const Recommendationsview({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppbar(title: 'Recommendations', back: true),
      body: BlocBuilder<RecommendationCubit, RecommendationState>(
        builder: (context, state) {
          if (state.loading) {
            return const RecommendationGridSkeleton();
          }

          if (state.error != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      state.error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        context.read<RecommendationCubit>().retry();
                      },
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state.recommendations.isEmpty) {
            return const Center(
              child: Text(
                'No recommendations available yet.',
                style: TextStyle(color: AppColors.tertiary),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: MediaCardGrid(
              items: state.recommendations,
              emptyMessage: 'No recommendations available yet.',
            ),
          );
        },
      ),
    );
  }
}
