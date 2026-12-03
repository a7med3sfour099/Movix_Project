import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:movixapp/Widgets/custom_elevated_button.dart';
import 'package:movixapp/Widgets/custom_outlined_button.dart';
import 'package:movixapp/Widgets/custom_text.dart';
import 'package:movixapp/Widgets/custom_text_field.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/core/services/app_navigation_service.dart';
import 'package:movixapp/core/utils/auth_validators.dart';
import 'package:movixapp/features/auth/widgets/custom_auth_appbar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/features/auth/cubit/auth_cubit.dart';
import 'package:movixapp/features/auth/cubit/auth_state.dart';
import 'package:movixapp/features/auth/widgets/custom_snackbar.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AuthCubit>();
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: CustomAppbar(title: 'Login'),
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Form(
                key: cubit.loginFormKey,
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
                      textFieldName: 'Email',
                      hint: 'Enter your email',
                      isPass: false,
                      controller: cubit.loginEmailController,
                      keyboard: TextInputType.emailAddress,
                      validator: AuthValidators.validateEmail,
                      icon: Icons.email_outlined,
                    ),
                    Gap(15),

                    /// Password field
                    CustomTextfield(
                      textFieldName: 'Password',
                      hint: 'Password',
                      isPass: true,
                      controller: cubit.passwordController,
                      textInputAction: TextInputAction.done,
                      icon: Icons.lock_outlined,
                      validator: AuthValidators.loginPassword,
                    ),
                    Gap(15),

                    /// Forgot Password
                    Row(
                      children: [
                        Spacer(),
                        InkWell(
                          onTap: () {
                            Navigator.pushNamed(context, '/forget-password');
                          },
                          child: CustomText(
                            text: 'Forgot Password?',
                            size: 16,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    Gap(15),

                    /// Login button
                    BlocConsumer<AuthCubit, AuthState>(
                      listener: (context, state) {
                        if (state is AuthLoginSuccess ||
                            state is AuthSocialLoginSuccess) {
                          showCustomSnackBar(
                            context,
                            message: "Login Successful!",
                          );
                          cubit.clearControllers();
                          Navigator.pushNamedAndRemoveUntil(
                            context,
                            '/home',
                            (route) => false,
                          );
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            AppNavigationService.instance
                                .handlePendingNotificationNavigation();
                          });
                        }

                        if (state is AuthFailure) {
                          showCustomSnackBar(
                            context,
                            message: state.message,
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
                              text: 'Login',
                              isLoading: isEmailLoading,
                              onPressed: isAnyLoading
                                  ? null
                                  : () {
                                      if (cubit.loginFormKey.currentState!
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
                            Gap(15),
                            CustomOutlinedButton(
                              imageUrl:
                                  'assets/auth_assets/google-icon-logo-svg.svg',
                              text: 'Continue with Google',
                              isLoading: isGoogleLoading,
                              onPressed: isAnyLoading
                                  ? null
                                  : () {
                                      context
                                          .read<AuthCubit>()
                                          .loginWithGoogle();
                                    },
                            ),
                            Gap(15),
                            CustomOutlinedButton(
                              imageUrl: 'assets/auth_assets/facebook-svg.svg',
                              text: 'Continue with Facebook',
                              isLoading: isFacebookLoading,
                              onPressed: isAnyLoading
                                  ? null
                                  : () {
                                      context
                                          .read<AuthCubit>()
                                          .loginWithFacebook();
                                    },
                            ),
                            Gap(15),
                            CustomOutlinedButton(
                              imageUrl: 'assets/auth_assets/twitter-x-svg.svg',
                              text: 'Continue with X',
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
                    Gap(15),

                    /// Don't have an account go to sign up
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CustomText(
                          text: 'Don\'t have an account?',
                          size: 16,
                          color: AppColors.secondary,
                        ),
                        Gap(5),
                        InkWell(
                          onTap: () {
                            Navigator.pushReplacementNamed(context, '/sign-up');
                          },
                          child: CustomText(
                            text: 'Sign Up',
                            size: 16,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    Gap(15),

                    /// Continue as guest
                    BlocBuilder<AuthCubit, AuthState>(
                      builder: (context, state) {
                        return CustomOutlinedButton(
                          text: 'Continue as Guest',
                          showIcon: false,
                          borderColor: state is AuthGuestLoading
                              ? AppColors.background
                              : AppColors.primary,
                          isLoading: state is AuthGuestLoading,
                          onPressed:
                              state is AuthLoading || state is AuthGuestLoading
                              ? null
                              : () async {
                                  await context
                                      .read<AuthCubit>()
                                      .enterGuestMode();

                                  if (!context.mounted) return;

                                  Navigator.pushNamedAndRemoveUntil(
                                    context,
                                    '/home',
                                    (route) => false,
                                  );
                                },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.person_outline,
                                color: AppColors.primary,
                                size: 24,
                              ),
                              Gap(8),
                              CustomText(
                                text: 'Continue as Guest',
                                size: 20,
                                color: AppColors.secondary,
                                weight: FontWeight.w500,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    Gap(8),
                    Center(
                      child: CustomText(
                        text: 'Explore MOVIX without creating an account.',
                        size: 12,
                        color: AppColors.secondary,
                        weight: FontWeight.w400,
                      ),
                    ),
                    Gap(15),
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
