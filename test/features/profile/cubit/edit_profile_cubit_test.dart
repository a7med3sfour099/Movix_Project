import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/features/profile/cubit/edit_profile_cubit.dart';
import 'package:movixapp/features/profile/data/profile_database.dart';

class MockProfileDatabase extends Mock implements ProfileDatabase {}

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockUser extends Mock implements User {}

void main() {
  late MockProfileDatabase database;
  late MockFirebaseAuth firebaseAuth;

  setUp(() {
    database = MockProfileDatabase();
    firebaseAuth = MockFirebaseAuth();
  });

  group('EditProfileCubit', () {
    test('loads the initial profile image', () async {
      when(
        () => database.getImagePath(),
      ).thenAnswer((_) async => '/tmp/profile.jpg');
      final cubit = EditProfileCubit(
        database: database,
        firebaseAuth: firebaseAuth,
      );

      await pumpEventQueue();

      expect(cubit.state.imagePath, '/tmp/profile.jpg');
      await cubit.close();
    });

    test('changeImage updates imagePath', () async {
      when(() => database.getImagePath()).thenAnswer((_) async => '');
      when(() => database.pickImage()).thenAnswer((_) async => '/tmp/new.jpg');
      final cubit = EditProfileCubit(
        database: database,
        firebaseAuth: firebaseAuth,
      );

      await cubit.changeImage();

      expect(cubit.state.imagePath, '/tmp/new.jpg');
      await cubit.close();
    });

    test(
      'saveProfile calls success when no authenticated user is found',
      () async {
        when(() => database.getImagePath()).thenAnswer((_) async => '');
        when(() => firebaseAuth.currentUser).thenReturn(null);
        final cubit = EditProfileCubit(
          database: database,
          firebaseAuth: firebaseAuth,
        );
        var successCalled = false;

        await cubit.saveProfile(
          'New Name',
          onSuccess: () => successCalled = true,
          onError: (_) {},
        );

        expect(successCalled, isTrue);
        expect(cubit.state.isLoading, isFalse);
        await cubit.close();
      },
    );

    test('saveProfile updates and reloads the Firebase display name', () async {
      when(() => database.getImagePath()).thenAnswer((_) async => '');
      final user = MockUser();
      when(() => firebaseAuth.currentUser).thenReturn(user);
      when(() => user.updateDisplayName(any())).thenAnswer((_) async {});
      when(user.reload).thenAnswer((_) async {});
      final cubit = EditProfileCubit(
        database: database,
        firebaseAuth: firebaseAuth,
      );

      var successCalled = false;
      await cubit.saveProfile(
        '  Ada Lovelace  ',
        onSuccess: () => successCalled = true,
        onError: (_) {},
      );

      verify(() => user.updateDisplayName('Ada Lovelace')).called(1);
      verify(user.reload).called(1);
      expect(successCalled, isTrue);
      await cubit.close();
    });
  });
}
