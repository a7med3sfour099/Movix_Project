import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/core/services/auth_service.dart';
import 'package:movixapp/features/auth/cubit/change_password_cubit.dart';
import 'package:movixapp/features/auth/views/change_password_view.dart';
import 'package:movixapp/l10n/app_localizations.dart';

import '../../../helpers/test_app.dart';

class MockAuthService extends Mock implements AuthService {}

void main() {
  late ChangePasswordCubit cubit;
  late MockAuthService mockAuthService;

  setUp(() {
    mockAuthService = MockAuthService();
    cubit = ChangePasswordCubit(service: mockAuthService);
  });

  tearDown(() async {
    await cubit.close();
  });

  Widget buildView({Locale locale = const Locale('en')}) {
    return buildTestApp(
      locale: locale,
      child: BlocProvider.value(value: cubit, child: const ChangePassword()),
    );
  }

  group('ChangePassword View', () {
    testWidgets('should display all password fields', (tester) async {
      await tester.pumpWidget(buildView());

      expect(find.byType(TextFormField), findsNWidgets(3));
      expect(find.byType(Form), findsOneWidget);
    });

    testWidgets('should display password labels in English', (tester) async {
      await tester.pumpWidget(buildView());

      final context = tester.element(find.byType(ChangePassword));
      final l10n = AppLocalizations.of(context)!;

      expect(find.text(l10n.currentPassword), findsOneWidget);
      expect(find.text(l10n.newPassword), findsOneWidget);
      expect(find.text(l10n.confirmPassword), findsNWidgets(2));
      expect(find.text(l10n.forgotPassword), findsOneWidget);
      expect(find.text(l10n.changePassword), findsNWidgets(2));
    });

    testWidgets('should display password labels in Arabic', (tester) async {
      await tester.pumpWidget(buildView(locale: const Locale('ar')));

      final context = tester.element(find.byType(ChangePassword));
      final l10n = AppLocalizations.of(context)!;

      expect(find.text(l10n.currentPassword), findsOneWidget);
      expect(find.text(l10n.newPassword), findsOneWidget);
      expect(find.text(l10n.confirmPassword), findsNWidgets(2));
      expect(find.text(l10n.changePassword), findsNWidgets(2));
    });

    testWidgets('should display password visibility controls', (tester) async {
      await tester.pumpWidget(buildView());

      final context = tester.element(find.byType(ChangePassword));
      final l10n = AppLocalizations.of(context)!;

      expect(find.byTooltip(l10n.showPassword), findsNWidgets(3));
    });
  });
}
