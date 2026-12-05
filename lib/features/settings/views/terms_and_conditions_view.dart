import 'package:flutter/material.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/features/auth/widgets/custom_auth_appbar.dart';
import 'package:movixapp/features/settings/widgets/about_card.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class TermsAndConditionsView extends StatelessWidget {
  const TermsAndConditionsView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppbar(
        title: l10n.termsAndConditions,
        back: true,
        onPressed: () => Navigator.maybePop(context),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            children: [
              AboutCard(
                leadingText: "01",
                title: l10n.acceptanceOfTerms,
                content: l10n.acceptanceOfTermsContent,
              ),
              SizedBox(height: 16),
              AboutCard(
                leadingText: "02",
                title: l10n.tmdbDataAndContent,
                content: l10n.tmdbDataAndContentText,
              ),
              SizedBox(height: 16),
              AboutCard(
                leadingText: "03",
                title: l10n.limitationOfLiability,
                content: l10n.limitationOfLiabilityContent,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
