
import 'package:flutter/material.dart';
import 'package:movixapp/core/bottom_bar.dart';
import 'package:movixapp/core/network/app_exception_localizer.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/features/auth/widgets/custom_auth_appbar.dart';
import 'package:movixapp/l10n/app_localizations.dart';

/// Shared layout for detail screens, including loading and error states.
class DetailsScaffold extends StatelessWidget {
  final String title;
  final bool loading;
  final AppException? error;
  final VoidCallback? onRetry;
  final Widget? body;
  final Widget? loadingBody;

  const DetailsScaffold({
    super.key,
    required this.title,
    this.loading = false,
    this.error,
    this.onRetry,
    this.body,
    this.loadingBody,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      bottomNavigationBar: const BottomBar(),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: CustomAppbar(title: title, back: true),
            ),
            Expanded(child: _content(context)),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final theme = Theme.of(context);

    if (loading) {
      return loadingBody ??
          Center(
            child: CircularProgressIndicator(
              color: theme.colorScheme.primary,
            ),
          );
    }

    if (error != null) {
      final l10n = AppLocalizations.of(context)!;
      final message = AppExceptionLocalizer.getMessage(l10n, error!);

      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: theme.colorScheme.onSurface,
              ),
            ),
            if (onRetry != null)
              TextButton(
                onPressed: onRetry,
                child: Text(
                  l10n.tryAgain,
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
          ],
        ),
      );
    }

    return body ?? const SizedBox.shrink();
  }
}
