import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/core/utils/auth_validators.dart';
import 'package:movixapp/features/auth/widgets/auth_error_localizer.dart';
import 'package:movixapp/features/auth/widgets/custom_auth_appbar.dart';
import 'package:movixapp/Widgets/custom_text.dart';
import 'package:movixapp/Widgets/custom_text_field.dart';
import 'package:gap/gap.dart';
import 'package:movixapp/features/auth/widgets/password_check_list.dart';
import 'package:movixapp/features/auth/widgets/password_req.dart';
import 'package:movixapp/Widgets/custom_elevated_button.dart';
import 'package:movixapp/features/auth/widgets/custom_snackbar.dart';
import 'package:movixapp/features/auth/cubit/change_password_cubit.dart';
import 'package:movixapp/features/auth/cubit/change_password_state.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class ChangePassword extends StatelessWidget {
  const ChangePassword({super.key});

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ChangePasswordCubit>();

    final primaryColor = Theme.of(context).colorScheme.primary;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: CustomAppbar(
          title: l10n.changePassword,
          back: true,
          onPressed: () {
            Navigator.pop(context);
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
                    /// Current Password field
                    CustomTextfield(
                      hint: 'Enter your current password',
                      isPass: true,
                      controller: cubit.currentPasswordController,
                      icon: Icons.lock_outlined,
                      textFieldName: l10n.currentPassword,
                      validator: (value) =>
                          AuthValidators.validateCurrentPassword(value, l10n),
                    ),
                    const Gap(15),

                    /// Forget Password button
                    Row(
                      children: [
                        Spacer(),
                        InkWell(
                          onTap: () {
                            cubit.clearControllers();
                            Navigator.pushNamed(context, '/forget-password');
                          },
                          child: CustomText(
                            text: l10n.forgotPassword,
                            size: 12,
                            color: primaryColor,
                            weight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const Gap(15),

                    /// New Password field
                    CustomTextfield(
                      hint: 'Enter your new password',
                      isPass: true,
                      controller: cubit.newPasswordController,
                      icon: Icons.lock_outlined,
                      textFieldName: l10n.newPassword,
                      validator: (value) =>
                          AuthValidators.validateStrongPassword(value, l10n),
                      onChanged: (_) => cubit.onPasswordChanged(),
                    ),
                    const Gap(10),

                    /// Password Requirements list
                    BlocBuilder<ChangePasswordCubit, ChangePasswordState>(
                      builder: (context, state) {
                        final cubit = context.read<ChangePasswordCubit>();
                        return PasswordChecklist(
                          password: cubit.newPasswordController.text,
                        );
                      },
                    ),
                    const Gap(15),

                    /// Confirm Password field
                    CustomTextfield(
                      hint: "Password Confirmation",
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
                    BlocBuilder<ChangePasswordCubit, ChangePasswordState>(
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

                    BlocConsumer<ChangePasswordCubit, ChangePasswordState>(
                      listener: (context, state) {
                        if (state is ChangePasswordSuccess) {
                          showCustomSnackBar(
                            context,
                            message: l10n.passwordChangedSuccessfully,
                          );
                          Navigator.pushNamedAndRemoveUntil(
                            context,
                            '/setting',
                            (_) => false,
                          );
                        } else if (state is ChangePasswordFailure) {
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
                          isLoading: state is ChangePasswordLoading,
                          text: l10n.changePassword,
                          size: isArabic ? 18 : 16,
                          onPressed: () {
                            if (cubit.formKey.currentState!.validate()) {
                              context
                                  .read<ChangePasswordCubit>()
                                  .changePassword(
                                    currentPassword:
                                        cubit.currentPasswordController.text,
                                    newPassword:
                                        cubit.newPasswordController.text,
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
