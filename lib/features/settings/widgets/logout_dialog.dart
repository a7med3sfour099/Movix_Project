import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/Widgets/are_you_sure_dialog.dart';
import 'package:movixapp/features/auth/cubit/auth_cubit.dart';
import 'package:movixapp/features/auth/cubit/auth_state.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class LogoutDialog extends StatelessWidget {
  const LogoutDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AreYouSureDialog(
      title: l10n.logoutQuestion,
      description: l10n.logoutConfirmationDescription,
      icon: Icons.logout_rounded,
      confirmText: l10n.logout,
      confirmIcon: Icons.logout_rounded,
      cancelText: l10n.cancel,
      onConfirm: () async {
        final navigator = Navigator.of(context, rootNavigator: true);
        final authCubit = context.read<AuthCubit>();
        // Close confirmation dialog.
        navigator.pop();
        // Sign out from Firebase.
        await authCubit.logout();
        // Return to root only if logout succeeded.
        if (navigator.mounted && authCubit.state is AuthInitial) {
          navigator.pushNamedAndRemoveUntil('/login', (route) => false);
        }
      },
    );
  }
}
