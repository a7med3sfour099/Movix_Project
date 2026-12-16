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
    test('saveProfile reports Firebase update failure', () async {
      when(() => database.getImagePath()).thenAnswer((_) async => '');
      final user = MockUser();

      when(() => firebaseAuth.currentUser).thenReturn(user);
      when(
        () => user.updateDisplayName(any()),
      ).thenThrow(Exception('Firebase update failed'));

      final cubit = EditProfileCubit(
        database: database,
        firebaseAuth: firebaseAuth,
      );

      String? receivedError;
      var successCalled = false;

      await cubit.saveProfile(
        'New Name',
        onSuccess: () => successCalled = true,
        onError: (error) => receivedError = error,
      );

      expect(successCalled, isFalse);
      expect(receivedError, contains('Firebase update failed'));
      expect(cubit.state.isLoading, isFalse);
      expect(cubit.state.error, isNotNull);

      await cubit.close();
    });

    test('saveProfile does not update Firebase when name is empty', () async {
      when(() => database.getImagePath()).thenAnswer((_) async => '');
      final user = MockUser();

      when(() => firebaseAuth.currentUser).thenReturn(user);

      final cubit = EditProfileCubit(
        database: database,
        firebaseAuth: firebaseAuth,
      );

      var successCalled = false;

      await cubit.saveProfile(
        '   ',
        onSuccess: () => successCalled = true,
        onError: (_) {},
      );

      verifyNever(() => user.updateDisplayName(any()));
      verifyNever(user.reload);
      expect(successCalled, isTrue);
      expect(cubit.state.isLoading, isFalse);

      await cubit.close();
    });

    test('changeImage keeps current image when picker is cancelled', () async {
      when(
        () => database.getImagePath(),
      ).thenAnswer((_) async => '/tmp/current.jpg');

      when(() => database.pickImage()).thenAnswer((_) async => '');

      final cubit = EditProfileCubit(
        database: database,
        firebaseAuth: firebaseAuth,
      );

      await pumpEventQueue();
      await cubit.changeImage();

      expect(cubit.state.imagePath, '/tmp/current.jpg');

      await cubit.close();
    });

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
