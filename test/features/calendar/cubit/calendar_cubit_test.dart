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
      date: DateTime(2026),
    ),
  );

  late MockFirebaseAuth auth;
  late MockUser user;
  late MockProfileDatabase database;
  late MockNotificationService notifications;
  late StreamController<User?> authChanges;

  final item = ReminderItem(
    id: 'reminder-1',
    category: 'MOVIE PREMIERE',
    title: 'Example',
    subtitle: 'Scheduled premiere',
    time: '8:00 PM',
    posterUrl: '',
    date: DateTime(2030, 5, 3),
    isEnabled: false,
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
      () => notifications.requestNotificationPermission(),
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
  });

  tearDown(() async {
    await authChanges.close();
  });

  CalendarCubit createCubit() => CalendarCubit(
    database: database,
    notifications: notifications,
    firebaseAuth: auth,
    authStateChanges: authChanges.stream,
  );

  Future<void> signInAndLoad(CalendarCubit cubit) async {
    authChanges.add(user);
    await pumpEventQueue();
  }

  group('CalendarCubit', () {
    test('initializes on the current date and month', () async {
      final cubit = createCubit();
      final now = DateTime.now();

      expect(cubit.state.selectedDate.year, now.year);
      expect(cubit.state.selectedDate.month, now.month);
      expect(cubit.state.currentMonth.day, 1);
      await cubit.close();
    });

    test('selectDate and month navigation update the state', () async {
      final cubit = createCubit();
      final selectedDate = DateTime(2026, 12, 12);
      cubit.selectDate(selectedDate);
      cubit.nextMonth();

      expect(cubit.state.selectedDate, selectedDate);
      expect(
        cubit.state.currentMonth,
        DateTime(DateTime.now().year, DateTime.now().month + 1),
      );

      cubit.previousMonth();
      expect(
        cubit.state.currentMonth,
        DateTime(DateTime.now().year, DateTime.now().month, 1),
      );
      await cubit.close();
    });

    test('loads reminders for the authenticated user', () async {
      when(
        () => database.getReminders('user-1'),
      ).thenAnswer((_) async => [item]);
      final cubit = createCubit();

      await signInAndLoad(cubit);

      expect(cubit.state.reminders, [item]);
      verify(() => database.getReminders('user-1')).called(1);
      await cubit.close();
    });

    test('adds a reminder and persists the resulting list', () async {
      final cubit = createCubit();
      await signInAndLoad(cubit);

      final added = await cubit.addReminder(item);

      expect(added, isTrue);
      expect(cubit.state.reminders, [item]);
      verify(() => database.saveReminders('user-1', [item])).called(1);
      await cubit.close();
    });

    test('rejects duplicate reminder IDs', () async {
      final cubit = createCubit();
      await signInAndLoad(cubit);
      await cubit.addReminder(item);

      final added = await cubit.addReminder(item);

      expect(added, isFalse);
      expect(cubit.state.reminders, [item]);
      expect(cubit.state.error, CalendarErrorMessage.failedToSaveReminder);
      await cubit.close();
    });

    test('reports an error when saving while signed out', () async {
      when(() => auth.currentUser).thenReturn(null);
      final cubit = createCubit();

      expect(await cubit.addReminder(item), isFalse);
      expect(cubit.state.error, CalendarErrorMessage.signInRequired);
      await cubit.close();
    });

    test('clearError clears the displayed error', () async {
      when(() => auth.currentUser).thenReturn(null);
      final cubit = createCubit();

      await cubit.addReminder(item);
      cubit.clearError();

      expect(cubit.state.error, isNull);
      await cubit.close();
    });
  });
}
