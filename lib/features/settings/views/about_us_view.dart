import 'package:flutter/material.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/features/auth/widgets/custom_auth_appbar.dart';
import 'package:movixapp/features/settings/widgets/about_card.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class AboutUsView extends StatelessWidget {
  const AboutUsView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppbar(
        title: l10n.aboutUs,
        back: true,
        onPressed: () => Navigator.maybePop(context),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            children: [
              AboutCard(
                icon: Icons.menu_book_rounded,
                title: l10n.applicationDescription,
                content: l10n.applicationDescriptionContent,
              ),
              const SizedBox(height: 16),
              AboutCard(
                icon: Icons.groups_outlined,
                title: l10n.teamInformation,
                content:
                    "Mazen Ashraf\nAli El-deen Maher\nAhmed Asfour\nShahd Farouk\nShahd Farghaly",
              ),
              const SizedBox(height: 16),
              AboutCard(
                icon: Icons.verified_outlined,
                title: l10n.appVersion,
                content: "1.0.0",
              ),
            ],
          ),
        ),
      ),
    );
  }
}
