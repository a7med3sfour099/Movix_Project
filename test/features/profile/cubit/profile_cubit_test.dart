import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/features/profile/cubit/profile_cubit.dart';
import 'package:movixapp/features/profile/data/profile_database.dart';

class MockProfileDatabase extends Mock implements ProfileDatabase {}

class MockUser extends Mock implements User {}

void main() {
  late MockProfileDatabase database;
  late StreamController<User?> authChanges;

  setUp(() {
    database = MockProfileDatabase();
    authChanges = StreamController<User?>();
  });

  tearDown(() async {
    await authChanges.close();
  });

  group('ProfileCubit', () {
    test('changeImage prevents concurrent image picking', () async {
      final completer = Completer<String>();

      when(() => database.getImagePath()).thenAnswer((_) async => '');

      when(() => database.pickImage()).thenAnswer((_) => completer.future);

      final cubit = ProfileCubit(
        database: database,
        authStateChanges: authChanges.stream,
      );

      final firstCall = cubit.changeImage();

      await pumpEventQueue();

      await cubit.changeImage();

      verify(() => database.pickImage()).called(1);

      completer.complete('/tmp/profile.jpg');
      await firstCall;

      expect(cubit.state, '/tmp/profile.jpg');

      await cubit.close();
    });
    test('changeImage prevents concurrent image picking', () async {
      final completer = Completer<String>();

      when(() => database.pickImage()).thenAnswer((_) => completer.future);

      final cubit = ProfileCubit(
        database: database,
        authStateChanges: authChanges.stream,
      );

      final firstCall = cubit.changeImage();
      await pumpEventQueue();

      await cubit.changeImage();

      verify(() => database.pickImage()).called(1);

      completer.complete('/tmp/picked.jpg');
      await firstCall;

      expect(cubit.state, '/tmp/picked.jpg');

      await cubit.close();
    });

    test('changeImage does not emit after cubit is closed', () async {
      final completer = Completer<String>();

      when(() => database.pickImage()).thenAnswer((_) => completer.future);

      final cubit = ProfileCubit(
        database: database,
        authStateChanges: authChanges.stream,
      );

      final changeImageFuture = cubit.changeImage();
      await pumpEventQueue();

      await cubit.close();

      completer.complete('/tmp/late.jpg');
      await changeImageFuture;

      expect(cubit.state, '');
    });
    test('starts empty and clears image when signed out', () async {
      final cubit = ProfileCubit(
        database: database,
        authStateChanges: authChanges.stream,
      );

      expect(cubit.state, '');
      authChanges.add(null);
      await pumpEventQueue();

      expect(cubit.state, '');
      await cubit.close();
    });

    test('loads the image for the signed-in user', () async {
      final user = MockUser();
      when(() => user.uid).thenReturn('user-1');
      when(
        () => database.getImagePath(),
      ).thenAnswer((_) async => '/tmp/profile.jpg');

      final cubit = ProfileCubit(
        database: database,
        authStateChanges: authChanges.stream,
      );

      authChanges.add(user);
      await pumpEventQueue();

      expect(cubit.state, '/tmp/profile.jpg');
      await cubit.close();
    });

    test('loadImage emits the database image path', () async {
      when(
        () => database.getImagePath(),
      ).thenAnswer((_) async => '/tmp/loaded.jpg');
      final cubit = ProfileCubit(
        database: database,
        authStateChanges: authChanges.stream,
      );

      await cubit.loadImage();

      expect(cubit.state, '/tmp/loaded.jpg');
      await cubit.close();
    });

    test('changeImage emits a picked image path', () async {
      when(
        () => database.pickImage(),
      ).thenAnswer((_) async => '/tmp/picked.jpg');
      final cubit = ProfileCubit(
        database: database,
        authStateChanges: authChanges.stream,
      );

      await cubit.changeImage();

      expect(cubit.state, '/tmp/picked.jpg');
      await cubit.close();
    });

    test('changeImage ignores a cancelled picker', () async {
      when(() => database.pickImage()).thenAnswer((_) async => '');
      final cubit = ProfileCubit(
        database: database,
        authStateChanges: authChanges.stream,
      );

      await cubit.changeImage();

      expect(cubit.state, '');
      await cubit.close();
    });
  });
}
