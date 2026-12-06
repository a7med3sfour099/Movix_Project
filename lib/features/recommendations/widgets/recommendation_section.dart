import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/Widgets/custom_text.dart';
import 'package:movixapp/Widgets/custom_text_button.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/features/home/widgets/media_card.dart';
import 'package:movixapp/features/home/widgets/section_skeleton.dart';
import 'package:movixapp/features/recommendations/cubit/recommendation_cubit.dart';
import 'package:movixapp/features/recommendations/cubit/recommendation_state.dart';
import 'package:movixapp/features/recommendations/views/recommendations_view.dart';

class RecommendationSection extends StatelessWidget {
  const RecommendationSection({super.key});

  void _openRecommendations(BuildContext context) {
    final cubit = context.read<RecommendationCubit>();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: const Recommendationsview(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RecommendationCubit, RecommendationState>(
      builder: (context, state) {
        if (state.loading) {
          return const SectionSkeleton();
        }

        if (state.error != null) {
          return SizedBox(
            height: 150,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    state.error!,
                    style: const TextStyle(color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                  TextButton(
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
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomText(
                  text: 'Recommended For You',
                  color: AppColors.secondary,
                  size: 18,
                  weight: FontWeight.w800,
                ),
                CustomTextButton(
                  onPressed: () => _openRecommendations(context),
                  text: 'See More',
                  color: AppColors.primary,
                  size: 12,
                  weight: FontWeight.bold,
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 300,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: state.recommendations.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  return MediaCard(item: state.recommendations[index]);
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
