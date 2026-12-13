import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/Widgets/custom_elevated_button.dart';
import 'package:movixapp/features/onboarding/cubit/onboarding_cubit.dart';
import 'package:movixapp/features/onboarding/data/onboarding_prefs.dart';
import 'package:movixapp/features/onboarding/widgets/onboarding_dots.dart';
import 'package:movixapp/features/onboarding/widgets/onboarding_page_layout.dart';
import 'package:movixapp/features/onboarding/widgets/onboarding_scene_1.dart';
import 'package:movixapp/features/onboarding/widgets/onboarding_scene_2.dart';
import 'package:movixapp/features/onboarding/widgets/onboarding_scene_3.dart';
import 'package:movixapp/features/onboarding/widgets/onboarding_scene_4.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  Future<void> _finish(BuildContext context) async {
    await OnboardingPrefs.markSeen();

    if (!context.mounted) return;

    Navigator.pushReplacementNamed(context, '/login');
  }

  List<Widget> _buildPages(OnboardingState state, AppLocalizations l10n) {
    final data = state.data;

    return [
      OnboardingPageLayout(
        illustration: OnboardingScene1(data: data),
        tagline: l10n.onboardingTagline1,
        title: l10n.onboardingTitle1,
        description: l10n.onboardingDescription1,
      ),
      OnboardingPageLayout(
        illustration: OnboardingScene2(data: data),
        tagline: l10n.onboardingTagline2,
        title: l10n.onboardingTitle2,
        description: l10n.onboardingDescription2,
      ),
      OnboardingPageLayout(
        illustration: OnboardingScene3(data: data),
        tagline: l10n.onboardingTagline3,
        title: l10n.onboardingTitle3,
        description: l10n.onboardingDescription3,
      ),
      OnboardingPageLayout(
        illustration: OnboardingScene4(data: data),
        tagline: l10n.onboardingTagline4,
        title: l10n.onboardingTitle4,
        description: l10n.onboardingDescription4,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OnboardingCubit(),
      child: Builder(
        builder: (context) {
          final cubit = context.read<OnboardingCubit>();
          final l10n = AppLocalizations.of(context)!;

          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            body: SafeArea(
              child: BlocBuilder<OnboardingCubit, OnboardingState>(
                builder: (context, state) {
                  final pages = _buildPages(state, l10n);

                  return Column(
                    children: [
                      _topBar(context, l10n),

                      Expanded(
                        child: PageView(
                          controller: cubit.pageController,
                          onPageChanged: cubit.pageChanged,
                          children: pages,
                        ),
                      ),

                      OnboardingDots(
                        count: OnboardingCubit.pageCount,
                        current: state.currentPage,
                      ),

                      const SizedBox(height: 20),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: CustomElevatedbutton(
                          text: cubit.isLastPage ? l10n.getStarted : l10n.next,
                          size: 16,
                          onPressed: cubit.isLastPage
                              ? () => _finish(context)
                              : cubit.nextPage,
                        ),
                      ),

                      const SizedBox(height: 24),
                    ],
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _topBar(BuildContext context, AppLocalizations l10n) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
      child: Row(
        children: [
          Image.asset('assets/images/logo.png', width: 28, height: 28),

          const SizedBox(width: 8),

          Text(
            'MOVIX',
            style: TextStyle(
              fontFamily: 'JakartaSans',
              color: colorScheme.primary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),

          const Spacer(),

          TextButton(
            onPressed: () => _finish(context),
            child: Text(
              l10n.skip,
              style: TextStyle(
                fontFamily: 'JakartaSans',
                color: colorScheme.onSurface.withValues(alpha: 0.7),
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
