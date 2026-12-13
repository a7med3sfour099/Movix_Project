
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/core/localization/locale_cubit.dart';
import 'package:movixapp/Widgets/custom_text.dart';
import 'package:movixapp/core/network/app_exception_localizer.dart';
import 'package:movixapp/features/home/cubit/hero_cubit.dart';
import 'package:movixapp/features/home/cubit/hero_state.dart';
import 'package:movixapp/features/home/widgets/hero_card.dart';
import 'package:movixapp/features/home/widgets/hero_skeleton.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class HeroSection extends StatelessWidget {
  final HeroCubit? cubit;

  const HeroSection({super.key, this.cubit});

  @override
  Widget build(BuildContext context) {
    final existingCubit = cubit;

    if (existingCubit != null) {
      return BlocProvider.value(
        value: existingCubit,
        child: const _HeroSectionBody(),
      );
    }

    return BlocProvider(
      create: (_) => HeroCubit()..loadMovie(),
      child: const _HeroSectionBody(),
    );
  }
}

class _HeroSectionBody extends StatelessWidget {
  const _HeroSectionBody();

  @override
  Widget build(BuildContext context) {
    return BlocListener<LocaleCubit, Locale>(
      listenWhen: (previous, current) =>
          previous.languageCode != current.languageCode,
      listener: (context, locale) {
        context.read<HeroCubit>().loadMovie();
      },
      child: BlocBuilder<HeroCubit, HeroState>(
        builder: (context, state) {
          final cubit = context.read<HeroCubit>();

          return switch (state) {
            HeroInitial() || HeroLoading() => const HeroSkeleton(),
            HeroLoaded(:final movie) => HeroCard(movie: movie),
            HeroFailure(:final message) => _messageBox(
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomText(
                    text: AppExceptionLocalizer.getMessage(
                      AppLocalizations.of(context)!,
                      message,
                    ),
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  TextButton(
                    onPressed: () => cubit.loadMovie(),
                    child: Text(AppLocalizations.of(context)!.tryAgain),
                  ),
                ],
              ),
            ),
          };
        },
      ),
    );
  }

  Widget _messageBox(Widget message) {
    return SizedBox(
      height: 260,
      child: Center(child: message),
    );
  }
}
