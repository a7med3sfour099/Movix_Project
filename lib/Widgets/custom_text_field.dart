
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:movixapp/Widgets/custom_text.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/features/auth/cubit/password_visibility_cubit.dart';

class CustomTextfield extends StatelessWidget {
  const CustomTextfield({
    super.key,
    required this.hint,
    required this.isPass,
    required this.controller,
    required this.textFieldName,
    this.keyboard,
    this.validator,
    this.onChanged,
    this.textInputAction,
    this.icon,
  });

  final String hint;
  final bool isPass;
  final TextEditingController controller;
  final TextInputType? keyboard;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final TextInputAction? textInputAction;
  final IconData? icon;
  final String textFieldName;

  @override
  Widget build(BuildContext context) {
    debugPrint('Building TextField: $textFieldName');

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final textColor = theme.colorScheme.onSurface;
    final primaryColor = theme.colorScheme.primary;
    final inputBackground = isDark
        ? AppColors.inputFieldBackground
        : LightColors.inputFieldBackground;

    final borderColor = isDark
        ? AppColors.background
        : LightColors.border;

    return BlocProvider(
      create: (_) => PasswordVisibilityCubit(initialValue: isPass),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            text: textFieldName,
            size: 20,
            color: textColor,
            weight: FontWeight.w500,
          ),
          const Gap(12),
          Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: BlocBuilder<PasswordVisibilityCubit, bool>(
              builder: (context, obscureText) {
                return Directionality(
                  textDirection: TextDirection.ltr,
                  child: TextFormField(
                    onChanged: onChanged,
                    textInputAction: textInputAction,
                    maxLines: 1,
                    style: TextStyle(color: textColor),
                    keyboardType: isPass
                        ? TextInputType.visiblePassword
                        : keyboard,
                    controller: controller,
                    cursorColor: primaryColor,
                    cursorHeight: 20,
                    validator: validator,
                    obscureText: obscureText,
                    decoration: InputDecoration(
                      prefixIcon: icon != null
                          ? SizedBox(
                              width: 48,
                              height: 48,
                              child: Icon(
                                icon,
                                color: textColor,
                                size: 22,
                              ),
                            )
                          : null,
                      suffixIcon: isPass
                          ? IconButton(
                              onPressed: () {
                                context
                                    .read<PasswordVisibilityCubit>()
                                    .toggleVisibility();
                              },
                              tooltip: obscureText
                                  ? 'Show password'
                                  : 'Hide password',
                              icon: Icon(
                                obscureText
                                    ? CupertinoIcons.eye_slash_fill
                                    : CupertinoIcons.eye_fill,
                                color: textColor,
                              ),
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: primaryColor,
                          width: 1,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: borderColor,
                          width: 1.5,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: primaryColor,
                          width: 2,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: theme.colorScheme.error,
                          width: 1.5,
                        ),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: theme.colorScheme.error,
                          width: 2,
                        ),
                      ),
                      hintText: hint,
                      labelStyle: TextStyle(
                        color: textColor,
                        fontSize: 18,
                      ),
                      hintStyle: TextStyle(
                        color: textColor.withValues(alpha: 0.6),
                      ),
                      fillColor: inputBackground,
                      filled: true,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
