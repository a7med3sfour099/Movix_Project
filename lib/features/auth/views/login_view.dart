import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:movixapp/Widgets/custom_elevated_button.dart';
import 'package:movixapp/Widgets/custom_outlined_button.dart';
import 'package:movixapp/Widgets/custom_text.dart';
import 'package:movixapp/Widgets/custom_text_field.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/core/routes/auth_keys.dart';
import 'package:movixapp/core/services/app_navigation_service.dart';
import 'package:movixapp/core/utils/auth_validators.dart';
import 'package:movixapp/features/auth/widgets/auth_error_localizer.dart';
import 'package:movixapp/features/auth/widgets/custom_auth_appbar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/features/auth/cubit/auth_cubit.dart';
import 'package:movixapp/features/auth/cubit/auth_state.dart';
import 'package:movixapp/features/auth/widgets/custom_snackbar.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<AuthCubit>();

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final primaryColor = theme.colorScheme.primary;
    final secondaryTextColor = isDark
        ? AppColors.secondary
        : LightColors.secondary;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: CustomAppbar(title: l10n.login),
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Form(
                key: AuthKeys.loginFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Login Icon
                    Center(
                      child: Image.asset(
                        'assets/auth_assets/login_icon.png',
                        height: 161,
                        width: 161,
                      ),
                    ),

                    /// Email fields
                    CustomTextfield(
                      textFieldName: l10n.email,
                      hint: 'example@ex.com',
                      isPass: false,
                      controller: cubit.loginEmailController,
                      keyboard: TextInputType.emailAddress,
                      validator: (value) =>
                          AuthValidators.validateEmail(value, l10n),
                      icon: Icons.email_outlined,
                    ),
                    const Gap(15),

                    /// Password field
                    CustomTextfield(
                      textFieldName: l10n.password,
                      hint: l10n.enterYourPassword,
                      isPass: true,
                      controller: cubit.passwordController,
                      textInputAction: TextInputAction.done,
                      icon: Icons.lock_outlined,
                      validator: (value) =>
                          AuthValidators.validateStrongPassword(value, l10n),
                    ),
                    const Gap(15),

                    /// Forgot Password
                    Row(
                      children: [
                        const Spacer(),
                        InkWell(
                          onTap: () {
                            Navigator.pushNamed(context, '/forget-password');
                          },
                          child: CustomText(
                            text: l10n.forgotPassword,
                            size: 16,
                            color: primaryColor,
                          ),
                        ),
                      ],
                    ),
                    const Gap(15),

                    /// Login button
                    BlocConsumer<AuthCubit, AuthState>(
                      listener: (context, state) {
                        if (state is AuthLoginSuccess ||
                            state is AuthSocialLoginSuccess ||
                            state is AuthGuest) {
                          showCustomSnackBar(
                            context,
                            message: l10n.loginSuccessful,
                          );
                          cubit.clearControllers();
                          if (context.mounted) {
                            Navigator.pushNamedAndRemoveUntil(
                              context,
                              '/home',
                              (route) => false,
                            );
                          }
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            AppNavigationService.instance
                                .handlePendingNotificationNavigation();
                          });
                        }

                        if (state is AuthFailure) {
                          showCustomSnackBar(
                            context,
                            message: AuthErrorLocalizer.getMessage(
                              context,
                              state.message,
                            ),
                            isError: true,
                          );
                        }
                      },
                      builder: (context, state) {
                        /// Check if the current state is AuthLoading to determine if the login process is ongoing
                        final isAnyLoading =
                            state is AuthLoading || state is AuthGuestLoading;

                        final isEmailLoading =
                            state is AuthLoading &&
                            state.authMethod == AuthMethod.email;

                        final isGoogleLoading =
                            state is AuthLoading &&
                            state.authMethod == AuthMethod.google;

                        final isFacebookLoading =
                            state is AuthLoading &&
                            state.authMethod == AuthMethod.facebook;

                        final isTwitterLoading =
                            state is AuthLoading &&
                            state.authMethod == AuthMethod.twitter;

                        return Column(
                          children: [
                            CustomElevatedbutton(
                              text: l10n.login,
                              isLoading: isEmailLoading,
                              onPressed: isAnyLoading
                                  ? null
                                  : () {
                                      if (AuthKeys.loginFormKey.currentState!
                                          .validate()) {
                                        context.read<AuthCubit>().login(
                                          email: cubit.loginEmailController.text
                                              .trim(),
                                          password:
                                              cubit.passwordController.text,
                                        );
                                      }
                                    },
                            ),
                            const Gap(15),
                            CustomOutlinedButton(
                              imageUrl:
                                  'assets/auth_assets/google-icon-logo-svg.svg',
                              text: l10n.continueWithGoogle,
                              isLoading: isGoogleLoading,
                              onPressed: isAnyLoading
                                  ? null
                                  : () {
                                      context
                                          .read<AuthCubit>()
                                          .loginWithGoogle();
                                    },
                            ),
                            const Gap(15),
                            CustomOutlinedButton(
                              imageUrl: 'assets/auth_assets/facebook-svg.svg',
                              text: l10n.continueWithFacebook,
                              isLoading: isFacebookLoading,
                              onPressed: isAnyLoading
                                  ? null
                                  : () {
                                      context
                                          .read<AuthCubit>()
                                          .loginWithFacebook();
                                    },
                            ),
                            const Gap(15),
                            CustomOutlinedButton(
                              imageUrl: 'assets/auth_assets/twitter-x-svg.svg',
                              text: l10n.continueWithX,
                              isLoading: isTwitterLoading,
                              onPressed: isAnyLoading
                                  ? null
                                  : () {
                                      context
                                          .read<AuthCubit>()
                                          .loginWithTwitter();
                                    },
                            ),
                          ],
                        );
                      },
                    ),
                    const Gap(15),

                    /// Don't have an account go to sign up
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CustomText(
                          text: l10n.dontHaveAccount,
                          size: 16,
                          color: secondaryTextColor,
                        ),
                        const Gap(5),
                        InkWell(
                          onTap: () {
                            Navigator.pushReplacementNamed(context, '/sign-up');
                          },
                          child: CustomText(
                            text: l10n.signUp,
                            size: 16,
                            color: primaryColor,
                          ),
                        ),
                      ],
                    ),
                    const Gap(15),

                    /// Continue as guest
                    BlocBuilder<AuthCubit, AuthState>(
                      builder: (context, state) {
                        return CustomOutlinedButton(
                          text: l10n.continueAsGuest,
                          showIcon: false,
                          borderColor: state is AuthGuestLoading
                              ? theme.scaffoldBackgroundColor
                              : primaryColor,
                          isLoading: state is AuthGuestLoading,
                          onPressed:
                              state is AuthLoading || state is AuthGuestLoading
                              ? null
                              : () async {
                                  await context
                                      .read<AuthCubit>()
                                      .enterGuestMode();
                                },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.person_outline,
                                color: primaryColor,
                                size: 24,
                              ),
                              const Gap(8),
                              CustomText(
                                text: l10n.continueAsGuest,
                                size: 20,
                                color: secondaryTextColor,
                                weight: FontWeight.w500,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const Gap(8),
                    Center(
                      child: CustomText(
                        text: l10n.guestExploreMessage,
                        size: 12,
                        color: secondaryTextColor,
                        weight: FontWeight.w400,
                      ),
                    ),
                    const Gap(15),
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
