import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/core/services/notification_service.dart';
import 'package:movixapp/features/calendar/cubit/calendar_cubit.dart';
import 'package:movixapp/features/calendar/cubit/calendar_state.dart';
import 'package:movixapp/features/calendar/data/reminder_item.dart';
import 'package:movixapp/features/profile/data/profile_database.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockUser extends Mock implements User {}

class MockProfileDatabase extends Mock implements ProfileDatabase {}

class MockNotificationService extends Mock implements NotificationService {}

void main() {
  registerFallbackValue(
    ReminderItem(
      id: '',
      category: '',
      title: '',
      subtitle: '',
      time: '',
      posterUrl: '',
      date: DateTime(2030),
    ),
  );

  late MockFirebaseAuth auth;
  late MockUser user;
  late MockProfileDatabase database;
  late MockNotificationService notifications;
  late StreamController<User?> authChanges;
  late CalendarCubit cubit;

  final item = ReminderItem(
    id: 'reminder-1',
    category: 'MOVIE PREMIERE',
    title: 'Example Movie',
    subtitle: 'Scheduled Premiere',
    time: '8:00 PM',
    posterUrl: '',
    date: DateTime(2030, 5, 3),
  );

  setUp(() {
    auth = MockFirebaseAuth();
    user = MockUser();
    database = MockProfileDatabase();
    notifications = MockNotificationService();
    authChanges = StreamController<User?>();

    when(() => auth.currentUser).thenReturn(user);
    when(() => user.uid).thenReturn('user-1');

    when(
      () => database.getReminders(any()),
    ).thenAnswer((_) async => <ReminderItem>[]);

    when(() => database.saveReminders(any(), any())).thenAnswer((_) async {});

    when(() => notifications.cancelAllNotifications()).thenAnswer((_) async {});

    when(
      () => notifications.cancelNotification(any()),
    ).thenAnswer((_) async {});

    when(
      () => notifications.canSendNotifications(),
    ).thenAnswer((_) async => true);

    when(
      () => notifications.scheduleReminder(
        id: any(named: 'id'),
        title: any(named: 'title'),
        body: any(named: 'body'),
        date: any(named: 'date'),
        repeat: any(named: 'repeat'),
        posterUrl: any(named: 'posterUrl'),
        mediaId: any(named: 'mediaId'),
        mediaType: any(named: 'mediaType'),
      ),
    ).thenAnswer((_) async {});

    cubit = CalendarCubit(
      database: database,
      notifications: notifications,
      firebaseAuth: auth,
      authStateChanges: authChanges.stream,
    );
  });

  tearDown(() async {
    await cubit.close();
    await authChanges.close();
  });

  Future<void> signInAndLoad() async {
    authChanges.add(user);
    await pumpEventQueue();
  }

  group('CalendarCubit extended', () {
    test('updates an existing reminder', () async {
      await signInAndLoad();

      await cubit.addReminder(item);

      final updated = item.copyWith(title: 'Updated Movie');

      final success = await cubit.updateReminder(updated);

      expect(success, isTrue);
      expect(cubit.state.reminders.single.title, 'Updated Movie');

      verify(() => database.saveReminders('user-1', [updated])).called(1);
    });

    test('rejects updating a reminder that does not exist', () async {
      await signInAndLoad();

      final success = await cubit.updateReminder(item);

      expect(success, isFalse);
      expect(cubit.state.error, CalendarErrorMessage.failedToSaveReminder);
    });

    test('disables reminder and cancels its notification', () async {
      await signInAndLoad();
      await cubit.addReminder(item);

      final success = await cubit.setReminderEnabled(item.id, false);

      expect(success, isTrue);
      expect(cubit.state.reminders.single.isEnabled, isFalse);

      verify(() => notifications.cancelNotification(item.id)).called(1);
    });

    test('enables reminder and schedules its notification', () async {
      await signInAndLoad();

      await cubit.addReminder(item.copyWith(isEnabled: false));

      final success = await cubit.setReminderEnabled(item.id, true);

      expect(success, isTrue);
      expect(cubit.state.reminders.single.isEnabled, isTrue);

      verify(
        () => notifications.scheduleReminder(
          id: item.id,
          title: item.title,
          body: item.subtitle,
          date: item.date,
          repeat: item.repeat,
          posterUrl: item.posterUrl,
          mediaId: item.mediaId,
          mediaType: item.mediaType,
        ),
      ).called(1);
    });

    test('removes reminder and cancels its notification', () async {
      await signInAndLoad();
      await cubit.addReminder(item);

      final success = await cubit.removeReminder(item.id);

      expect(success, isTrue);
      expect(cubit.state.reminders, isEmpty);

      verify(() => notifications.cancelNotification(item.id)).called(1);
    });

    test('rejects removing a reminder that does not exist', () async {
      await signInAndLoad();

      final success = await cubit.removeReminder('unknown');

      expect(success, isFalse);
      expect(cubit.state.error, CalendarErrorMessage.failedToSaveReminder);
    });

    test('reports missing notification permission', () async {
      await signInAndLoad();

      when(
        () => notifications.canSendNotifications(),
      ).thenAnswer((_) async => false);

      final success = await cubit.addReminder(item);

      expect(success, isTrue);
      expect(cubit.state.reminders, [item]);
      expect(
        cubit.state.error,
        CalendarErrorMessage.notificationPermissionNotGranted,
      );

      verify(() => database.saveReminders('user-1', [item])).called(1);
      verifyNever(
        () => notifications.scheduleReminder(
          id: any(named: 'id'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          date: any(named: 'date'),
          repeat: any(named: 'repeat'),
          posterUrl: any(named: 'posterUrl'),
          mediaId: any(named: 'mediaId'),
          mediaType: any(named: 'mediaType'),
        ),
      );
    });

    test('clears reminders when user signs out', () async {
      await signInAndLoad();
      await cubit.addReminder(item);

      when(() => auth.currentUser).thenReturn(null);
      authChanges.add(null);
      await pumpEventQueue();

      expect(cubit.state.reminders, isEmpty);

      verify(() => notifications.cancelAllNotifications()).called(2);
    });

    test('reports database loading failure', () async {
      when(
        () => database.getReminders('user-1'),
      ).thenThrow(Exception('Database error'));

      await signInAndLoad();

      expect(cubit.state.error, CalendarErrorMessage.failedToLoadReminders);
    });

    test('loads reminders sorted by date', () async {
      final later = item.copyWith(id: 'later', date: DateTime(2030, 5, 10));
      final earlier = item.copyWith(id: 'earlier', date: DateTime(2030, 5, 1));

      when(
        () => database.getReminders('user-1'),
      ).thenAnswer((_) async => [later, earlier]);

      await signInAndLoad();

      expect(cubit.state.reminders.map((e) => e.id).toList(), [
        'earlier',
        'later',
      ]);
    });
  });
}
