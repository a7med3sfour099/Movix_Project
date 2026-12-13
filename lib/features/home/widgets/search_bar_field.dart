
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/core/constants/app_colors.dart';

/// How long every search in the app waits after the last typed letter
/// before it starts searching. Change it here to change it everywhere.
const searchDelay = Duration(seconds: 3);

class CustomSearchBar extends StatelessWidget {
  final String hint;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final TextEditingController? controller;

  final bool autofocus;

  // Opens the Search screen when tapped instead of allowing text input.
  final bool readOnly;
  final VoidCallback? onTap;

  const CustomSearchBar({
    super.key,
    required this.hint,
    required this.onChanged,
    required this.onSubmitted,
    this.controller,
    this.autofocus = false,
    this.readOnly = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final primaryColor = Theme.of(context).colorScheme.primary;

    final textColor = isDark
        ? AppColors.secondary
        : LightColors.secondary;

    final hintColor = isDark
        ? AppColors.tertiary
        : LightColors.tertiary;

    final fillColor = isDark
        ? AppColors.quaternary
        : LightColors.inputSurface;

    return TextField(
      controller: controller,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      autofocus: autofocus,
      readOnly: readOnly,
      onTap: onTap,

      // No cursor / selection handles on the Home bar, it is only a button.
      showCursor: !readOnly,
      enableInteractiveSelection: !readOnly,
      textInputAction: TextInputAction.search,

      cursorColor: primaryColor,

      style: TextStyle(
        color: textColor,
        fontSize: 15,
      ),

      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: hintColor,
          fontSize: 15,
        ),

        prefixIcon: Icon(
          Symbols.search,
          color: hintColor,
          weight: 200,
        ),

        filled: true,
        fillColor: fillColor,

        contentPadding: const EdgeInsets.symmetric(vertical: 14),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
