import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/core/services/notification_service.dart';
import 'package:movixapp/features/profile/data/profile_database.dart';
import 'package:movixapp/features/settings/cubit/settings_cubit.dart';

class MockNotificationService extends Mock implements NotificationService {}

class MockProfileDatabase extends Mock implements ProfileDatabase {}

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockNotificationService notificationService;
  late MockProfileDatabase database;
  late MockFirebaseAuth firebaseAuth;

  setUp(() {
    notificationService = MockNotificationService();
    database = MockProfileDatabase();
    firebaseAuth = MockFirebaseAuth();

    when(
      () => notificationService.areNotificationsEnabled(),
    ).thenAnswer((_) async => false);

    when(
      () => notificationService.isNotificationPermissionGranted(),
    ).thenAnswer((_) async => true);
  });

  test('Initial state should be false', () async {
    final cubit = SettingsCubit(
      notificationService: notificationService,
      database: database,
      firebaseAuth: firebaseAuth,
    );

    expect(cubit.state, false);

    await cubit.close();
  });

  test('Should load notification setting as false', () async {
    final cubit = SettingsCubit(
      notificationService: notificationService,
      database: database,
      firebaseAuth: firebaseAuth,
    );

    await Future<void>.delayed(Duration.zero);

    expect(cubit.state, false);

    await cubit.close();
  });

  test('Should enable notifications when permission is granted', () async {
    when(
      () => notificationService.requestNotificationPermission(),
    ).thenAnswer((_) async => true);

    when(
      () => notificationService.setNotificationsEnabled(true),
    ).thenAnswer((_) async {});

    final cubit = SettingsCubit(
      notificationService: notificationService,
      database: database,
      firebaseAuth: firebaseAuth,
    );

    final result = await cubit.toggleNotifications(true);

    expect(result, NotificationToggleResult.enabled);
    expect(cubit.state, true);

    verify(() => notificationService.requestNotificationPermission()).called(1);

    verify(() => notificationService.setNotificationsEnabled(true)).called(1);

    await cubit.close();
  });

  test('Should disable notifications when permission is denied', () async {
    when(
      () => notificationService.setNotificationsEnabled(false),
    ).thenAnswer((_) async {});

    when(
      () => notificationService.requestNotificationPermission(),
    ).thenAnswer((_) async => false);

    final cubit = SettingsCubit(
      notificationService: notificationService,
      database: database,
      firebaseAuth: firebaseAuth,
    );

    final result = await cubit.toggleNotifications(true);

    expect(result, NotificationToggleResult.permissionDenied);
    expect(cubit.state, false);

    verify(() => notificationService.requestNotificationPermission()).called(1);

    verify(() => notificationService.setNotificationsEnabled(false)).called(1);

    verifyNever(() => database.getReminders(any()));

    await cubit.close();
  });

  test('Should not enable switch if OS permission is denied', () async {
    when(
      () => notificationService.areNotificationsEnabled(),
    ).thenAnswer((_) async => true);

    when(
      () => notificationService.isNotificationPermissionGranted(),
    ).thenAnswer((_) async => false);

    final cubit = SettingsCubit(
      notificationService: notificationService,
      database: database,
      firebaseAuth: firebaseAuth,
    );

    await Future<void>.delayed(Duration.zero);

    expect(cubit.state, false);

    await cubit.close();
  });

  test(
    'Should restore saved enabled setting when permission is granted',
    () async {
      when(
        () => notificationService.areNotificationsEnabled(),
      ).thenAnswer((_) async => true);

      final cubit = SettingsCubit(
        notificationService: notificationService,
        database: database,
        firebaseAuth: firebaseAuth,
      );

      await Future<void>.delayed(Duration.zero);

      expect(cubit.state, true);

      await cubit.close();
    },
  );

  test('Should refresh setting when OS permission changes', () async {
    var permissionGranted = true;

    when(
      () => notificationService.areNotificationsEnabled(),
    ).thenAnswer((_) async => true);

    when(
      () => notificationService.isNotificationPermissionGranted(),
    ).thenAnswer((_) async => permissionGranted);

    final cubit = SettingsCubit(
      notificationService: notificationService,
      database: database,
      firebaseAuth: firebaseAuth,
    );

    await Future<void>.delayed(Duration.zero);

    expect(cubit.state, true);

    permissionGranted = false;

    await cubit.refreshNotificationSetting();

    expect(cubit.state, false);

    await cubit.close();
  });

  test('Should not restore reminders when permission is denied', () async {
    when(
      () => notificationService.setNotificationsEnabled(false),
    ).thenAnswer((_) async {});

    when(
      () => notificationService.requestNotificationPermission(),
    ).thenAnswer((_) async => false);

    final cubit = SettingsCubit(
      notificationService: notificationService,
      database: database,
      firebaseAuth: firebaseAuth,
    );

    final result = await cubit.toggleNotifications(true);

    expect(result, NotificationToggleResult.permissionDenied);
    expect(cubit.state, false);

    verifyNever(() => database.getReminders(any()));

    await cubit.close();
  });

  test('Should restore saved setting when updating fails', () async {
    when(
      () => notificationService.areNotificationsEnabled(),
    ).thenAnswer((_) async => true);

    when(() => notificationService.setNotificationsEnabled(false)).thenAnswer((
      _,
    ) async {
      throw Exception('Failed to save setting');
    });

    final cubit = SettingsCubit(
      notificationService: notificationService,
      database: database,
      firebaseAuth: firebaseAuth,
    );

    await Future<void>.delayed(Duration.zero);

    expect(cubit.state, true);

    final result = await cubit.toggleNotifications(false);

    expect(result, NotificationToggleResult.failed);
    expect(cubit.state, true);

    await cubit.close();
  });
}
