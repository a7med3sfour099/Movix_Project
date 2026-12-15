import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:movixapp/core/localization/locale_cubit.dart';
import 'package:movixapp/core/services/auth_service.dart';
import 'package:movixapp/core/theme/app_theme_cubit.dart';

import 'package:movixapp/features/auth/widgets/custom_auth_appbar.dart';
import 'package:movixapp/features/settings/cubit/settings_cubit.dart';
import 'package:movixapp/features/settings/styles/settings_text_styles.dart';
import 'package:movixapp/features/settings/widgets/language_dialog.dart';
import 'package:movixapp/features/settings/widgets/logout_button.dart';
import 'package:movixapp/features/settings/widgets/logout_dialog.dart';
import 'package:movixapp/features/settings/widgets/settings_switch_tile.dart';
import 'package:movixapp/features/settings/widgets/settings_tile.dart';

import 'package:movixapp/l10n/app_localizations.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  static const _tileGap = SizedBox(height: 12);

  Future<void> _handleNotificationToggle(
    BuildContext context,
    bool value,
  ) async {
    final l10n = AppLocalizations.of(context)!;

    final result = await context.read<SettingsCubit>().toggleNotifications(
      value,
    );

    if (!context.mounted) return;

    if (result == NotificationToggleResult.permissionDenied) {
      await _showPermissionDialog(context);
    } else if (result == NotificationToggleResult.failed) {
      _showMessage(context, l10n.notificationSettingsUpdateFailed);
    }
  }

  Future<void> _showPermissionDialog(BuildContext context) async {
    AppLocalizations.of(context)!;

    final shouldOpenSettings = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final dialogL10n = AppLocalizations.of(dialogContext)!;

        return AlertDialog(
          title: Text(dialogL10n.notificationPermissionTitle),
          content: Text(dialogL10n.notificationPermissionDescription),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: Text(dialogL10n.cancel),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: Text(dialogL10n.openSettings),
            ),
          ],
        );
      },
    );

    if (shouldOpenSettings != true || !context.mounted) return;

    await context.read<SettingsCubit>().openNotificationSettings();
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocProvider(
      create: (_) => SettingsCubit(),
      child: Scaffold(
        appBar: CustomAppbar(
          title: l10n.settings,
          back: true,
          onPressed: () => Navigator.maybePop(context),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile Section
                Text(
                  l10n.profile,
                  style: SettingsTextStyles.sectionTitle(context),
                ),

                _tileGap,

                SettingsTile(
                  title: l10n.editProfile,
                  onTap: () {
                    Navigator.pushNamed(context, '/edit-profile');
                  },
                ),

                FutureBuilder<bool>(
                  future: authService.value.signedInWithPassword,
                  builder: (context, snapshot) {
                    if (snapshot.data != true) {
                      return const SizedBox.shrink();
                    }

                    return Column(
                      children: [
                        _tileGap,
                        SettingsTile(
                          title: l10n.changePassword,
                          onTap: () {
                            Navigator.pushNamed(context, '/change-password');
                          },
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 20),

                // Preferences Section
                Text(
                  l10n.preference,
                  style: SettingsTextStyles.sectionTitle(context),
                ),

                _tileGap,

                // Notifications Switch
                BlocBuilder<SettingsCubit, bool>(
                  builder: (context, state) {
                    return SettingsSwitchTile(
                      title: l10n.notifications,
                      value: state,
                      onChanged: (value) {
                        _handleNotificationToggle(context, value);
                      },
                    );
                  },
                ),

                _tileGap,

                // Dark Mode Switch
                BlocBuilder<ThemeCubit, ThemeMode>(
                  builder: (context, themeMode) {
                    final isDarkMode = themeMode == ThemeMode.dark;

                    return SettingsSwitchTile(
                      title: l10n.darkMode,
                      value: isDarkMode,
                      onChanged: (value) {
                        context.read<ThemeCubit>().toggleTheme(value);
                      },
                    );
                  },
                ),

                _tileGap,

                // Language Tile
                BlocBuilder<LocaleCubit, Locale>(
                  builder: (context, locale) {
                    return SettingsTile(
                      title: l10n.language,
                      trailing: Text(
                        locale.languageCode == 'ar'
                            ? l10n.arabic
                            : l10n.english,
                        style: SettingsTextStyles.tileTitle(context),
                      ),
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (dialogContext) {
                            return LanguageDialog(
                              currentLanguage: locale.languageCode,
                            );
                          },
                        );
                      },
                    );
                  },
                ),

                const SizedBox(height: 20),

                // About Section
                Text(
                  l10n.about,
                  style: SettingsTextStyles.sectionTitle(context),
                ),

                _tileGap,

                SettingsTile(
                  title: l10n.aboutApp,
                  onTap: () {
                    Navigator.pushNamed(context, '/about-us');
                  },
                ),

                _tileGap,

                SettingsTile(
                  title: l10n.privacyPolicy,
                  onTap: () {
                    Navigator.pushNamed(context, '/privacy-policy');
                  },
                ),

                _tileGap,

                SettingsTile(
                  title: l10n.termsAndConditions,
                  onTap: () {
                    Navigator.pushNamed(context, '/terms-and-conditions');
                  },
                ),

                const SizedBox(height: 15),

                // Logout Button
                Center(
                  child: LogoutButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (dialogContext) {
                          return const LogoutDialog();
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
