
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

  test('Should disable notifications when permission is denied', () async {
    when(
      () => notificationService.setNotificationsEnabled(true),
    ).thenAnswer((_) async {});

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

    await Future<void>.delayed(Duration.zero);

    await cubit.toggleNotifications(true);

    expect(cubit.state, false);

    verify(
      () => notificationService.requestNotificationPermission(),
    ).called(1);

    verify(
      () => notificationService.setNotificationsEnabled(false),
    ).called(1);

    verifyNever(() => database.getReminders(any()));

    await cubit.close();
  });

  test('Should restore saved enabled setting', () async {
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
  });

  test('Should not restore reminders when permission is denied', () async {
    when(
      () => notificationService.setNotificationsEnabled(true),
    ).thenAnswer((_) async {});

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

    await Future<void>.delayed(Duration.zero);

    await cubit.toggleNotifications(true);

    expect(cubit.state, false);

    verify(
      () => notificationService.requestNotificationPermission(),
    ).called(1);

    verify(
      () => notificationService.setNotificationsEnabled(false),
    ).called(1);

    verifyNever(() => database.getReminders(any()));

    await cubit.close();
  });

  test('Should restore saved setting when updating fails', () async {
    when(
      () => notificationService.areNotificationsEnabled(),
    ).thenAnswer((_) async => true);

    when(
      () => notificationService.setNotificationsEnabled(false),
    ).thenAnswer((_) async {
      throw Exception('Failed to save setting');
    });

    final cubit = SettingsCubit(
      notificationService: notificationService,
      database: database,
      firebaseAuth: firebaseAuth,
    );

    await Future<void>.delayed(Duration.zero);

    await cubit.toggleNotifications(false);

    expect(cubit.state, true);

    await cubit.close();
  });
}
