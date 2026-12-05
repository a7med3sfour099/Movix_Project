import 'package:flutter/material.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/features/auth/widgets/custom_auth_appbar.dart';
import 'package:movixapp/features/settings/widgets/about_card.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class PrivacyPolicyView extends StatelessWidget {
  const PrivacyPolicyView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppbar(
        title: l10n.privacyPolicy,
        back: true,
        onPressed: () => Navigator.maybePop(context),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            children: [
              AboutCard(
                icon: Icons.inventory_2_outlined,
                title: l10n.informationWeCollect,
                content: l10n.informationWeCollectContent,
              ),
              SizedBox(height: 16),
              AboutCard(
                icon: Icons.inventory_2_outlined,
                title: l10n.tmdbApiIntegration,
                content: l10n.tmdbApiIntegrationContent,
              ),
              SizedBox(height: 16),
              AboutCard(
                icon: Icons.grid_view_rounded,
                title: l10n.localOfflineStorage,
                content: l10n.localOfflineStorageContent,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
