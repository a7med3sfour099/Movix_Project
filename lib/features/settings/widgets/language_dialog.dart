
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/Widgets/custom_text.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/core/localization/locale_cubit.dart';
import 'package:movixapp/features/settings/cubit/language_selection_state.dart';
import 'package:movixapp/features/settings/cubit/language_selection_cubit.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class LanguageDialog extends StatelessWidget {
  final String currentLanguage;

  const LanguageDialog({super.key, required this.currentLanguage});

  void _confirmLanguage(BuildContext context, String languageCode) {
    context.read<LocaleCubit>().changeLanguage(languageCode);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor =
        isDark ? AppColors.background : LightColors.background;
    final titleColor =
        isDark ? AppColors.secondary : LightColors.secondary;
    final subtitleColor =
        isDark ? AppColors.mutedText : LightColors.tertiary;
    final primaryColor =
        isDark ? AppColors.primary : LightColors.primary;

    return BlocProvider(
      create: (_) => LanguageSelectionCubit(currentLanguage),
      child: BlocBuilder<LanguageSelectionCubit, LanguageSelectionState>(
        builder: (context, state) {
          return Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            insetPadding: const EdgeInsets.symmetric(horizontal: 28),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.chooseYourLanguage,
                    style: TextStyle(
                      color: titleColor,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.selectYourPreferredLanguage,
                    style: TextStyle(
                      color: subtitleColor,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 24),

                  _LanguageOption(
                    title: l10n.english,
                    subtitle: 'English',
                    flag: '🇬🇧',
                    isSelected: state.selectedLanguage == 'en',
                    onTap: () {
                      context.read<LanguageSelectionCubit>().selectLanguage(
                        'en',
                      );
                    },
                  ),

                  const SizedBox(height: 12),

                  _LanguageOption(
                    title: l10n.arabic,
                    subtitle: 'Arabic',
                    flag: '🇪🇬',
                    isSelected: state.selectedLanguage == 'ar',
                    onTap: () {
                      context.read<LanguageSelectionCubit>().selectLanguage(
                        'ar',
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          child: CustomText(
                            text: l10n.cancel,
                            color: titleColor,
                            weight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            _confirmLanguage(context, state.selectedLanguage);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor.withValues(
                              alpha: 0.75,
                            ),
                            foregroundColor: titleColor,
                          ),
                          child: CustomText(
                            text: l10n.confirm,
                            color: isDark ? Colors.white : Colors.white,
                            weight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  final String title;
  final String subtitle;
  final String flag;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageOption({
    required this.title,
    required this.subtitle,
    required this.flag,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final primaryColor =
        isDark ? AppColors.primary : LightColors.primary;
    final titleColor =
        isDark ? AppColors.secondary : LightColors.secondary;
    final subtitleColor =
        isDark ? AppColors.mutedText : LightColors.tertiary;

    final unselectedBackground = isDark
        ? Colors.white.withValues(alpha: 0.04)
        : LightColors.inputFieldBackground.withValues(alpha: 0.35);

    final unselectedBorder = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : LightColors.border;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          decoration: BoxDecoration(
            color: isSelected
                ? primaryColor.withValues(alpha: 0.15)
                : unselectedBackground,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? primaryColor : unselectedBorder,
            ),
          ),
          child: Row(
            children: [
              Text(flag, style: const TextStyle(fontSize: 26)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: titleColor,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: subtitleColor,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                isSelected ? Icons.check_circle : Icons.circle_outlined,
                color: isSelected ? primaryColor : subtitleColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
