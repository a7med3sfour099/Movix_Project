import 'package:flutter/material.dart';
import 'package:movixapp/core/utils/auth_validators.dart';
import 'package:movixapp/features/auth/cubit/forget_password_state.dart';
import 'package:movixapp/features/auth/widgets/auth_error_localizer.dart';
import 'package:movixapp/features/auth/widgets/custom_auth_appbar.dart';
import 'package:movixapp/Widgets/custom_text.dart';
import 'package:movixapp/Widgets/custom_text_field.dart';
import 'package:gap/gap.dart';
import 'package:movixapp/Widgets/custom_elevated_button.dart';
import 'package:movixapp/features/auth/widgets/custom_snackbar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/features/auth/cubit/forget_password_cubit.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class ForgetPassword extends StatelessWidget {
  const ForgetPassword({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final cubit = context.read<ForgetPasswordCubit>();

    final theme = Theme.of(context);
    final descriptionColor = theme.colorScheme.onSurface;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: CustomAppbar(
          title: l10n.forgetPasswordTitle,
          back: true,
          onPressed: () => Navigator.pop(context),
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
                    /// Email field
                    CustomTextfield(
                      hint: 'example@ex.com',
                      isPass: false,
                      controller: cubit.emailController,
                      keyboard: TextInputType.emailAddress,
                      icon: Icons.email_outlined,
                      textFieldName: l10n.email,
                      validator: (value) =>
                          AuthValidators.validateEmail(value, l10n),
                    ),
                    const Gap(12),
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 8.0),
                      child: CustomText(
                        text: l10n.forgetPasswordDescription,
                        color: descriptionColor,
                        size: isArabic ? 15 : 12,
                      ),
                    ),
                    const Gap(20),
                    BlocConsumer<ForgetPasswordCubit, ForgetPasswordState>(
                      listener: (context, state) {
                        if (state is ForgetPasswordSuccess) {
                          showCustomSnackBar(
                            context,
                            message: l10n.passwordResetEmailSent,
                          );
                          cubit.clearControllers();
                        }

                        if (state is ForgetPasswordFailure) {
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
                          text: l10n.resetPassword,
                          size: isArabic ? 18 : 16,
                          isLoading: state is ForgetPasswordLoading,
                          onPressed: () {
                            if (cubit.formKey.currentState!.validate()) {
                              cubit.forgetPassword();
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
