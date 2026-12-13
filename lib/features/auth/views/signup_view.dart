import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/core/routes/auth_keys.dart';
import 'package:movixapp/core/utils/auth_validators.dart';
import 'package:movixapp/features/auth/widgets/auth_error_localizer.dart';
import 'package:movixapp/features/auth/widgets/custom_auth_appbar.dart';
import 'package:movixapp/Widgets/custom_text.dart';
import 'package:movixapp/Widgets/custom_text_field.dart';
import 'package:gap/gap.dart';
import 'package:movixapp/features/auth/widgets/password_check_list.dart';
import 'package:movixapp/features/auth/widgets/password_req.dart';
import 'package:movixapp/Widgets/custom_elevated_button.dart';
import 'package:movixapp/Widgets/custom_text_button.dart';
import 'package:movixapp/features/auth/widgets/custom_snackbar.dart';
import 'package:movixapp/features/auth/cubit/auth_cubit.dart';
import 'package:movixapp/features/auth/cubit/auth_state.dart';
import 'package:movixapp/l10n/app_localizations.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class SignupView extends StatelessWidget {
  const SignupView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<AuthCubit>();

    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: CustomAppbar(title: l10n.createAccount, back: false),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 4.w.clamp(12.0, 24.0),
                  vertical: 2.h.clamp(12.0, 24.0),
                ),
                child: SingleChildScrollView(
                  child: Form(
                    key: AuthKeys.signupFormKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// Name field
                        CustomTextfield(
                          hint: l10n.enterYourName,
                          isPass: false,
                          controller: cubit.nameController,
                          icon: Icons.person_2_outlined,
                          textFieldName: l10n.name,
                          validator: (value) =>
                              AuthValidators.validateName(value, l10n),
                        ),
                        Gap((2.h).clamp(12.0, 20.0)),

                        /// Email field
                        CustomTextfield(
                          hint: 'example@ex.com',
                          isPass: false,
                          controller: cubit.signupEmailController,
                          keyboard: TextInputType.emailAddress,
                          icon: Icons.email_outlined,
                          textFieldName: l10n.email,
                          validator: (value) =>
                              AuthValidators.validateEmail(value, l10n),
                        ),
                        Gap((2.h).clamp(12.0, 20.0)),

                        /// Password field
                        CustomTextfield(
                          hint: l10n.enterYourPassword,
                          isPass: true,
                          controller: cubit.passwordController,
                          icon: Icons.lock_outlined,
                          textFieldName: l10n.password,
                          validator: (value) =>
                              AuthValidators.validateStrongPassword(
                                value,
                                l10n,
                              ),
                          onChanged: (value) {
                            context.read<AuthCubit>().updatePasswordFields(
                              password: value,
                              confirmPassword:
                                  cubit.confirmPasswordController.text,
                            );
                          },
                        ),
                        Gap((1.h).clamp(8.0, 16.0)),

                        /// Password checklist
                        BlocBuilder<AuthCubit, AuthState>(
                          builder: (context, state) {
                            final cubit = context.read<AuthCubit>();
                            return PasswordChecklist(
                              password: cubit.passwordController.text,
                            );
                          },
                        ),
                        Gap((2.h).clamp(12.0, 20.0)),

                        /// Confirm password field
                        CustomTextfield(
                          hint: l10n.passwordConfirmation,
                          isPass: true,
                          controller: cubit.confirmPasswordController,
                          icon: Icons.lock_outlined,
                          textFieldName: l10n.confirmPassword,
                          onChanged: (value) {
                            context.read<AuthCubit>().updatePasswordFields(
                              password: cubit.passwordController.text,
                              confirmPassword: value,
                            );
                          },
                          validator: (value) =>
                              AuthValidators.validateConfirmPassword(
                                value,
                                cubit.confirmPasswordController.text,
                                l10n,
                              ),
                        ),

                        /// Password match checklist
                        BlocBuilder<AuthCubit, AuthState>(
                          builder: (context, state) {
                            return PasswordRequirement(
                              text: l10n.passwordMustMatch,
                              isChecked:
                                  cubit
                                      .confirmPasswordController
                                      .text
                                      .isNotEmpty &&
                                  cubit.passwordController.text ==
                                      cubit.confirmPasswordController.text,
                            );
                          },
                        ),
                        Gap((2.5.h).clamp(12.0, 20.0)),

                        /// Sign up button
                        BlocConsumer<AuthCubit, AuthState>(
                          listener: (context, state) {
                            if (state is AuthSignupSuccess) {
                              showCustomSnackBar(
                                context,
                                message: l10n.accountCreatedVerifyEmail,
                              );
                              final email = cubit.signupEmailController.text
                                  .trim();
                              cubit.clearControllers(clearLoginEmail: false);
                              cubit.loginEmailController.text = email;
                              Navigator.pushReplacementNamed(context, '/login');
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
                            return CustomElevatedbutton(
                              text: l10n.createAccount,
                              isLoading: state is AuthLoading,
                              onPressed: () {
                                if (AuthKeys.signupFormKey.currentState!
                                    .validate()) {
                                  context.read<AuthCubit>().signUp(
                                    userName: cubit.nameController.text,
                                    email: cubit.signupEmailController.text,
                                    password: cubit.passwordController.text,
                                  );
                                }
                              },
                            );
                          },
                        ),
                        Gap((2.h).clamp(12.0, 20.0)),

                        /// Convert to Login button
                        Center(
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 4,
                            children: [
                              CustomText(text: l10n.alreadyHaveAccount),
                              CustomTextButton(
                                text: l10n.login,
                                color: primaryColor,
                                size: 16,
                                weight: FontWeight.normal,
                                onPressed: () {
                                  Navigator.pushReplacementNamed(
                                    context,
                                    '/login',
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
