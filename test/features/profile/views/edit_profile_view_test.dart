import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/features/profile/cubit/edit_profile_cubit.dart';
import 'package:movixapp/features/profile/cubit/profile_cubit.dart';
import 'package:movixapp/features/profile/data/profile_database.dart';
import 'package:movixapp/features/profile/views/edit_profile_view.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockUser extends Mock implements User {}

class MockProfileDatabase extends Mock implements ProfileDatabase {}

void main() {
  late MockFirebaseAuth firebaseAuth;
  late MockProfileDatabase database;
  late MockUser user;

  setUp(() {
    firebaseAuth = MockFirebaseAuth();
    database = MockProfileDatabase();
    user = MockUser();

    when(() => database.getImagePath()).thenAnswer((_) async => '');
    when(() => firebaseAuth.currentUser).thenReturn(user);
  });

  Future<void> pumpEditProfileView(
    WidgetTester tester,
    EditProfileCubit editCubit,
  ) async {
    final profileCubit = ProfileCubit(
      database: database,
      authStateChanges: const Stream.empty(),
    );

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [BlocProvider<ProfileCubit>.value(value: profileCubit)],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: EditProfileView(firebaseAuth: firebaseAuth, cubit: editCubit),
        ),
      ),
    );

    await tester.pump();

    addTearDown(() async {
      await editCubit.close();
      await profileCubit.close();
    });
  }

  group('EditProfileView', () {
    testWidgets('displays name, email and verified status', (tester) async {
      when(() => user.displayName).thenReturn('Ada Lovelace');
      when(() => user.email).thenReturn('ada@example.com');
      when(() => user.emailVerified).thenReturn(true);

      final editCubit = EditProfileCubit(
        database: database,
        firebaseAuth: firebaseAuth,
      );

      await pumpEditProfileView(tester, editCubit);

      expect(find.text('Ada Lovelace'), findsOneWidget);
      expect(find.text('ada@example.com'), findsOneWidget);
      expect(find.text('Verified'), findsOneWidget);
      expect(find.text('Save Changes'), findsWidgets);
    });

    testWidgets('hides verified status for an unverified email', (
      tester,
    ) async {
      when(() => user.displayName).thenReturn('Ada Lovelace');
      when(() => user.email).thenReturn('ada@example.com');
      when(() => user.emailVerified).thenReturn(false);

      final editCubit = EditProfileCubit(
        database: database,
        firebaseAuth: firebaseAuth,
      );

      await pumpEditProfileView(tester, editCubit);

      expect(find.text('Ada Lovelace'), findsOneWidget);
      expect(find.text('ada@example.com'), findsOneWidget);
      expect(find.text('Verified'), findsNothing);
    });

    testWidgets('displays fallback text when user has no email', (
      tester,
    ) async {
      when(() => user.displayName).thenReturn('Ada Lovelace');
      when(() => user.email).thenReturn(null);
      when(() => user.emailVerified).thenReturn(false);

      final editCubit = EditProfileCubit(
        database: database,
        firebaseAuth: firebaseAuth,
      );

      await pumpEditProfileView(tester, editCubit);

      final l10n = AppLocalizations.of(
        tester.element(find.byType(EditProfileView)),
      )!;

      expect(find.text(l10n.noEmail), findsOneWidget);
      expect(find.text('Verified'), findsNothing);
    });
  });
}
