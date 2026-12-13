
import 'package:flutter/material.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/features/auth/widgets/custom_auth_appbar.dart';
import 'package:gap/gap.dart';
import 'package:movixapp/Widgets/custom_text.dart';
import 'package:movixapp/Widgets/custom_elevated_button.dart';
import 'package:movixapp/features/Errors/custom_circular_icon.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/core/network/internet_cubit.dart';
import 'package:movixapp/features/auth/widgets/custom_snackbar.dart';
import 'package:movixapp/core/bottom_bar.dart';
import 'package:movixapp/features/library/data/library_filter.dart';
import 'package:movixapp/core/routes/nav_key.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class OfflineErrorView extends StatelessWidget {
  const OfflineErrorView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final secondaryTextColor = isDark
        ? AppColors.secondary
        : LightColors.secondary;
    final buttonContentColor = isDark
        ? AppColors.darkSurface
        : Colors.white;

    return BlocListener<InternetCubit, InternetState>(
      listenWhen: (previous, current) =>
          current.errorType != null && previous.errorType != current.errorType,
      listener: (context, state) {
        final message = switch (state.errorType) {
          InternetErrorType.noConnection => l10n.internetNoConnection,
          InternetErrorType.unknown => l10n.internetUnknownError,
          null => null,
        };

        if (message != null) {
          showCustomSnackBar(context, message: message, isError: true);
        }
      },
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: CustomAppbar(title: "", back: false),
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Center(
                child: Column(
                  children: [
                    const Gap(100),
                    CustomCircularIcon(icon: Icons.cloud_off),
                    const Gap(8),
                    CustomText(
                      text: l10n.youreOffline,
                      size: 28,
                      weight: FontWeight.bold,
                      color: theme.colorScheme.onSurface,
                    ),
                    const Gap(12),
                    CustomText(
                      text: l10n.offlineDescription,
                      height: 1.2,
                      maxLines: 3,
                      weight: FontWeight.w300,
                      color: secondaryTextColor,
                      size: 14,
                    ),
                    const Gap(35),

                    // Go to Library
                    CustomElevatedbutton(
                      text: "",
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.video_library_outlined,
                            size: 22,
                            color: buttonContentColor,
                          ),
                          const Gap(5),
                          CustomText(
                            text: l10n.goToLibrary,
                            color: buttonContentColor,
                            weight: FontWeight.bold,
                          ),
                        ],
                      ),
                      onPressed: () {
                        final navigatorContext =
                            NavKey.navigatorKey.currentContext;

                        if (navigatorContext == null) return;

                        navigatorContext
                            .read<InternetCubit>()
                            .dismissOfflineScreen();
                        BottomBar.open(
                          navigatorContext,
                          2,
                          libraryFilter: MediaFilter.all,
                          allowOffline: true,
                        );
                      },
                    ),

                    const Gap(15),

                    // Retry connection
                    BlocBuilder<InternetCubit, InternetState>(
                      builder: (context, state) {
                        return CustomElevatedbutton(
                          text: "",
                          isLoading: state.isLoading,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.refresh,
                                size: 22,
                                color: buttonContentColor,
                              ),
                              const Gap(5),
                              CustomText(
                                text: l10n.retryConnection,
                                color: buttonContentColor,
                                weight: FontWeight.bold,
                              ),
                            ],
                          ),
                          onPressed: () {
                            context.read<InternetCubit>().checkConnection();
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
