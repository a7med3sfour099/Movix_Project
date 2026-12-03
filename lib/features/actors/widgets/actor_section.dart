import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/Widgets/custom_text.dart';
import 'package:movixapp/features/actors/cubit/actors_section_cubit.dart';
import 'package:movixapp/features/actors/data/actors_repository.dart';
import 'package:movixapp/features/actors/widgets/actor_card.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/features/actors/widgets/actor_section_skeleton.dart';

class ActorSection extends StatelessWidget {
  final String title;
  final String path;
  final VoidCallback? onSeeMore;
  final ActorsRepository? repository;

  const ActorSection({
    super.key,
    required this.title,
    required this.path,
    this.onSeeMore,
    this.repository,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ActorSectionCubit(repository ?? ActorsRepository(), path),
      child: _ActorSectionBody(title: title, onSeeMore: onSeeMore),
    );
  }
}

class _ActorSectionBody extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeMore;

  const _ActorSectionBody({required this.title, this.onSeeMore});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CustomText(text: title, size: 18, weight: FontWeight.w800),
            InkWell(
              onTap: onSeeMore,
              child: const CustomText(
                text: 'See More',
                color: AppColors.primary,
                size: 13,
                weight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        BlocBuilder<ActorSectionCubit, ActorSectionState>(
          builder: (context, state) {
            if (state.loading) {
              return const ActorSectionSkeleton();
            }
            if (state.error != null) {
              return _errorBox(context, state.error!);
            }
            final data = state.data;
            if (data == null || data.items.isEmpty) {
              return _box(const CustomText(text: 'Nothing here yet'));
            }
            return SizedBox(
              height: 290,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: data.items.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, index) =>
                    ActorCard(actor: data.items[index]),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _errorBox(BuildContext context, String error) {
    return _box(
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomText(text: error),
          TextButton(
            onPressed: () {
              context.read<ActorSectionCubit>().load();
            },
            child: const Text('Try again'),
          ),
        ],
      ),
    );
  }

  Widget _box(Widget child) =>
      SizedBox(height: 290, child: Center(child: child));
}
