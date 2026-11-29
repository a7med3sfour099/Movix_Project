import 'package:flutter/material.dart';
import 'package:movixapp/features/auth/widgets/custom_auth_appbar.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/features/settings/styles/settings_text_styles.dart';
import 'package:movixapp/features/settings/widgets/settings_tile.dart';
import 'package:movixapp/features/settings/widgets/settings_switch_tile.dart';
import 'package:movixapp/features/settings/widgets/logout_button.dart';
import 'package:movixapp/features/settings/widgets/logout_dialog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/features/settings/cubit/settings_cubit.dart';
import 'package:movixapp/core/services/auth_service.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  static const _tileGap = SizedBox(height: 12);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SettingsCubit(),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: CustomAppbar(
          title: "Settings",
          back: true,
          onPressed: () => Navigator.maybePop(context),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Profile", style: SettingsTextStyles.sectionTitle),
                _tileGap,
                SettingsTile(
                  title: "Edit Profile",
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
                          title: "Change Password",
                          onTap: () {
                            Navigator.pushNamed(context, '/change-password');
                          },
                        ),
                      ],
                    );
                  },
                ),
                SizedBox(height: 20),
                Text("Preference", style: SettingsTextStyles.sectionTitle),
                _tileGap,
                BlocBuilder<SettingsCubit, bool>(
                  builder: (context, state) {
                    return SettingsSwitchTile(
                      title: "Notifications",
                      value: state,
                      onChanged: (value) {
                        context.read<SettingsCubit>().toggleNotifications(
                          value,
                        );
                      },
                    );
                  },
                ),
                SizedBox(height: 20),
                Text("About", style: SettingsTextStyles.sectionTitle),
                _tileGap,
                SettingsTile(
                  title: "About App",
                  onTap: () {
                    Navigator.pushNamed(context, '/about-us');
                  },
                ),
                _tileGap,
                SettingsTile(
                  title: "Privacy Policy",
                  onTap: () {
                    Navigator.pushNamed(context, '/privacy-policy');
                  },
                ),
                _tileGap,
                SettingsTile(
                  title: "Terms & Conditions",
                  onTap: () {
                    Navigator.pushNamed(context, '/terms-and-conditions');
                  },
                ),
                SizedBox(height: 15),
                Center(
                  child: LogoutButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (dialogContext) => const LogoutDialog(),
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
