import 'package:flutter/widgets.dart';
import 'package:movixapp/features/auth/widgets/password_req.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class PasswordChecklist extends StatelessWidget {
  final String password;
  const PasswordChecklist({super.key, required this.password});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PasswordRequirement(
          text: l10n.passwordMinLength,
          isChecked: password.length >= 8,
        ),

        PasswordRequirement(
          text: l10n.passwordUppercase,
          isChecked: RegExp(r'[A-Z]').hasMatch(password),
        ),

        PasswordRequirement(
          text: l10n.passwordLowercase,
          isChecked: RegExp(r'[a-z]').hasMatch(password),
        ),

        PasswordRequirement(
          text: l10n.passwordNumberSpecial,
          isChecked:
              RegExp(r'[0-9]').hasMatch(password) &&
              RegExp(r'[^a-zA-Z0-9]').hasMatch(password),
        ),
      ],
    );
    //   },
    // );
  }
}
