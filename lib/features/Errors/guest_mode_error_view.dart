
import 'package:flutter/material.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/features/auth/widgets/custom_auth_appbar.dart';
import 'package:gap/gap.dart';
import 'package:movixapp/Widgets/custom_text.dart';
import 'package:movixapp/Widgets/custom_elevated_button.dart';
import 'package:movixapp/Widgets/custom_text_button.dart';
import 'package:movixapp/features/Errors/custom_circular_icon.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class GuestModeErrorView extends StatelessWidget {
  const GuestModeErrorView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final textColor = theme.colorScheme.onSurface;
    final secondaryTextColor = isDark
        ? AppColors.secondary
        : LightColors.secondary;
    final primaryColor = theme.colorScheme.primary;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: CustomAppbar(title: "", back: true),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Center(
              child: Column(
                children: [
                  const Gap(100),
                  CustomCircularIcon(
                    icon: Icons.lock,
                  ),
                  const Gap(8),
                  CustomText(
                    text: l10n.loginRequired,
                    size: 28,
                    weight: FontWeight.bold,
                    color: textColor,
                  ),
                  const Gap(12),
                  CustomText(
                    text: l10n.guestModeDescription,
                    height: 1.2,
                    maxLines: 3,
                    weight: FontWeight.w300,
                    color: secondaryTextColor,
                  ),
                  const Gap(15),
                  CustomElevatedbutton(
                    text: l10n.login,
                    onPressed: () {
                      Navigator.pushNamed(context, '/login');
                    },
                  ),
                  const Gap(15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CustomText(
                        text: l10n.dontHaveAccount,
                        color: secondaryTextColor,
                        weight: FontWeight.w500,
                      ),
                      const Gap(2),
                      CustomTextButton(
                        text: l10n.signUp,
                        color: primaryColor,
                        size: 16,
                        weight: FontWeight.bold,
                        onPressed: () {
                          Navigator.pushNamed(context, '/sign-up');
                        },
                      ),
                    ],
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
