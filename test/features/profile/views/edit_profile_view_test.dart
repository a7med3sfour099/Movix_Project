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
  testWidgets('EditProfileView displays name and email', (tester) async {
    final firebaseAuth = MockFirebaseAuth();
    final user = MockUser();
    final database = MockProfileDatabase();
    when(() => database.getImagePath()).thenAnswer((_) async => '');
    when(() => firebaseAuth.currentUser).thenReturn(user);
    when(() => user.displayName).thenReturn('Ada Lovelace');
    when(() => user.email).thenReturn('ada@example.com');
    when(() => user.emailVerified).thenReturn(true);

    final editCubit = EditProfileCubit(
      database: database,
      firebaseAuth: firebaseAuth,
    );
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

    expect(find.text('Ada Lovelace'), findsOneWidget);
    expect(find.text('ada@example.com'), findsOneWidget);
    expect(find.text('Verified'), findsOneWidget);
    expect(find.text('Save Changes'), findsWidgets);

    await editCubit.close();
    await profileCubit.close();
  });
}
