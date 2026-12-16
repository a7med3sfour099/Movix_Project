import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/core/services/app_navigation_service.dart';
import 'package:movixapp/core/services/auth_service.dart';
import 'package:movixapp/core/utils/auth_validators.dart';
import 'package:movixapp/features/auth/cubit/forget_password_state.dart';
import 'package:movixapp/features/auth/cubit/reset_password_cubit.dart';
import 'package:movixapp/features/auth/widgets/auth_error_localizer.dart';
import 'package:movixapp/features/auth/widgets/custom_auth_appbar.dart';
import 'package:movixapp/Widgets/custom_text_field.dart';
import 'package:gap/gap.dart';
import 'package:movixapp/features/auth/widgets/password_check_list.dart';
import 'package:movixapp/features/auth/widgets/password_req.dart';
import 'package:movixapp/Widgets/custom_elevated_button.dart';
import 'package:movixapp/features/auth/widgets/custom_snackbar.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class ResetPassword extends StatelessWidget {
  const ResetPassword({super.key, required this.oobCode, this.service});

  final String oobCode;
  final AuthService? service;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ResetPasswordCubit(oobCode: oobCode, service: service),
      child: const _ResetPasswordBody(),
    );
  }
}

class _ResetPasswordBody extends StatelessWidget {
  const _ResetPasswordBody();

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ResetPasswordCubit>();

    final theme = Theme.of(context);

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: CustomAppbar(
          title: l10n.resetPassword,
          back: true,
          onPressed: () {
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/login',
              (route) => false,
            );
          },
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: SingleChildScrollView(
              child: Form(
                key: cubit.formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// New Password field
                    CustomTextfield(
                      hint: l10n.enterNewPassword,
                      isPass: true,
                      controller: cubit.newPasswordController,
                      icon: Icons.lock_outlined,
                      textFieldName: l10n.newPassword,
                      validator: (value) =>
                          AuthValidators.validateStrongPassword(value, l10n),
                      onChanged: (_) => cubit.onPasswordChanged(),
                    ),
                    const Gap(15),

                    /// Password Requirements
                    BlocBuilder<ResetPasswordCubit, ForgetPasswordState>(
                      builder: (context, state) {
                        return PasswordChecklist(
                          password: cubit.newPasswordController.text,
                        );
                      },
                    ),
                    const Gap(15),

                    /// Confirm Password field
                    CustomTextfield(
                      hint: l10n.passwordConfirmation,
                      isPass: true,
                      controller: cubit.confirmPasswordController,
                      icon: Icons.lock_outlined,
                      textFieldName: l10n.confirmPassword,
                      onChanged: (_) => cubit.onPasswordChanged(),
                      validator: (value) =>
                          AuthValidators.validateConfirmPassword(
                            value,
                            cubit.newPasswordController.text,
                            l10n,
                          ),
                    ),

                    BlocBuilder<ResetPasswordCubit, ForgetPasswordState>(
                      builder: (context, state) {
                        return PasswordRequirement(
                          text: l10n.passwordMustMatch,
                          isChecked:
                              cubit.confirmPasswordController.text.isNotEmpty &&
                              cubit.newPasswordController.text ==
                                  cubit.confirmPasswordController.text,
                        );
                      },
                    ),
                    const Gap(20),

                    /// Reset button
                    BlocConsumer<ResetPasswordCubit, ForgetPasswordState>(
                      listener: (context, state) async {
                        if (state is ResetPasswordSuccess) {
                          await AppNavigationService.instance
                              .clearPasswordResetLink();
                          if (!context.mounted) return;
                          showCustomSnackBar(
                            context,
                            message: l10n.passwordResetSuccessfully,
                          );
                          Navigator.pushNamedAndRemoveUntil(
                            context,
                            "/login",
                            (route) => false,
                          );
                          cubit.clearControllers();
                        } else if (state is ResetPasswordFailure) {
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
                        return CustomElevatedbutton(
                          isLoading: state is ResetPasswordLoading,
                          text: l10n.resetPassword,
                          size: isArabic ? 18 : 16,
                          onPressed: () {
                            if (cubit.formKey.currentState!.validate()) {
                              cubit.resetPassword(
                                newPassword: cubit.newPasswordController.text,
                              );
                            }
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
