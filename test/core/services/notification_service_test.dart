import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:movixapp/core/services/notification_service.dart';
import 'package:timezone/timezone.dart' as tz;

class MockFlutterLocalNotificationsPlugin extends Mock
    implements FlutterLocalNotificationsPlugin {}

const MethodChannel timezoneChannel = MethodChannel('flutter_timezone');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockFlutterLocalNotificationsPlugin plugin;
  late NotificationService notificationService;

  setUpAll(() {
    registerFallbackValue(
      InitializationSettings(
        android: const AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: const DarwinInitializationSettings(),
      ),
    );

    registerFallbackValue(tz.TZDateTime.utc(2026, 1, 1));
    registerFallbackValue(const NotificationDetails());
    registerFallbackValue(AndroidScheduleMode.exactAllowWhileIdle);
  });

  setUp(() {
    // A new user has notifications disabled by default.
    SharedPreferences.setMockInitialValues({});

    plugin = MockFlutterLocalNotificationsPlugin();

    notificationService = NotificationService.test(notifications: plugin);

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(timezoneChannel, (call) async {
          return {'identifier': 'UTC', 'name': 'UTC'};
        });

    when(
      () => plugin.initialize(
        settings: any(named: 'settings'),
        onDidReceiveNotificationResponse: any(
          named: 'onDidReceiveNotificationResponse',
        ),
      ),
    ).thenAnswer((_) async => true);

    when(
      () => plugin.getNotificationAppLaunchDetails(),
    ).thenAnswer((_) async => null);

    when(
      () => plugin.zonedSchedule(
        id: any(named: 'id'),
        scheduledDate: any(named: 'scheduledDate'),
        notificationDetails: any(named: 'notificationDetails'),
        androidScheduleMode: any(named: 'androidScheduleMode'),
        title: any(named: 'title'),
        body: any(named: 'body'),
        payload: any(named: 'payload'),
        matchDateTimeComponents: any(named: 'matchDateTimeComponents'),
      ),
    ).thenAnswer((_) async {});

    when(() => plugin.cancel(id: any(named: 'id'))).thenAnswer((_) async {});

    when(() => plugin.cancelAll()).thenAnswer((_) async {});
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(timezoneChannel, null);
  });

  group('areNotificationsEnabled', () {
    test('Should return false by default for a new user', () async {
      expect(await notificationService.areNotificationsEnabled(), false);
    });

    test('Should return false when saved setting is false', () async {
      SharedPreferences.setMockInitialValues({'notifications_enabled': false});

      expect(await notificationService.areNotificationsEnabled(), false);
    });

    test('Should return true when saved setting is true', () async {
      SharedPreferences.setMockInitialValues({'notifications_enabled': true});

      expect(await notificationService.areNotificationsEnabled(), true);
    });
  });

  group('setNotificationsEnabled', () {
    test('Should cancel all notifications when disabled', () async {
      await notificationService.setNotificationsEnabled(false);

      verify(() => plugin.cancelAll()).called(1);
    });

    test('Should save true successfully', () async {
      await notificationService.setNotificationsEnabled(true);

      final preferences = await SharedPreferences.getInstance();

      expect(preferences.getBool('notifications_enabled'), true);
    });

    test('Should save false successfully', () async {
      await notificationService.setNotificationsEnabled(false);

      final preferences = await SharedPreferences.getInstance();

      expect(preferences.getBool('notifications_enabled'), false);
    });
  });

  group('scheduleReminder', () {
    test(
      'Should schedule daily reminder with correct repeat setting',
      () async {
        SharedPreferences.setMockInitialValues({'notifications_enabled': true});

        await notificationService.scheduleReminder(
          id: 'daily_movie',
          title: 'Daily Movie',
          body: 'Daily reminder',
          date: DateTime.now().subtract(const Duration(days: 1)),
          repeat: 'daily',
        );

        verify(
          () => plugin.zonedSchedule(
            id: any(named: 'id'),
            title: 'Daily Movie',
            body: 'Daily reminder',
            scheduledDate: any(named: 'scheduledDate'),
            notificationDetails: any(named: 'notificationDetails'),
            androidScheduleMode: any(named: 'androidScheduleMode'),
            matchDateTimeComponents: DateTimeComponents.time,
            payload: any(named: 'payload'),
          ),
        ).called(1);
      },
    );

    test('Should include movie information in notification payload', () async {
      SharedPreferences.setMockInitialValues({'notifications_enabled': true});

      await notificationService.scheduleReminder(
        id: 'movie_payload',
        title: 'Test Movie',
        body: 'Movie reminder',
        date: DateTime.now().add(const Duration(days: 1)),
        mediaId: 123,
        mediaType: 'movie',
      );

      verify(
        () => plugin.zonedSchedule(
          id: any(named: 'id'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          scheduledDate: any(named: 'scheduledDate'),
          notificationDetails: any(named: 'notificationDetails'),
          androidScheduleMode: any(named: 'androidScheduleMode'),
          matchDateTimeComponents: any(named: 'matchDateTimeComponents'),
          payload: '{"mediaId":123,"mediaType":"movie"}',
        ),
      ).called(1);
    });

    test('Should not schedule when notifications are disabled', () async {
      SharedPreferences.setMockInitialValues({'notifications_enabled': false});

      await notificationService.scheduleReminder(
        id: 'movie_1',
        title: 'Test Movie',
        body: 'Movie reminder',
        date: DateTime.now().add(const Duration(days: 1)),
      );

      verifyNever(
        () => plugin.zonedSchedule(
          id: any(named: 'id'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          scheduledDate: any(named: 'scheduledDate'),
          notificationDetails: any(named: 'notificationDetails'),
          androidScheduleMode: any(named: 'androidScheduleMode'),
          matchDateTimeComponents: any(named: 'matchDateTimeComponents'),
          payload: any(named: 'payload'),
        ),
      );
    });

    test('Should schedule a reminder successfully', () async {
      SharedPreferences.setMockInitialValues({'notifications_enabled': true});

      final reminderDate = DateTime.now().add(const Duration(days: 1));

      await notificationService.scheduleReminder(
        id: 'movie_test_1',
        title: 'Test Movie',
        body: 'Your movie starts soon!',
        date: reminderDate,
      );

      final verification = verify(
        () => plugin.zonedSchedule(
          id: captureAny(named: 'id'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          scheduledDate: any(named: 'scheduledDate'),
          notificationDetails: any(named: 'notificationDetails'),
          androidScheduleMode: any(named: 'androidScheduleMode'),
          matchDateTimeComponents: any(named: 'matchDateTimeComponents'),
          payload: any(named: 'payload'),
        ),
      );

      verification.called(1);

      final scheduledId = verification.captured.single as int;

      expect(scheduledId, greaterThan(0));
    });

    test('Should not schedule a reminder with a past date', () async {
      SharedPreferences.setMockInitialValues({'notifications_enabled': true});

      await notificationService.scheduleReminder(
        id: 'movie_past',
        title: 'Past Movie',
        body: 'Past reminder',
        date: DateTime.now().subtract(const Duration(days: 1)),
      );

      verifyNever(
        () => plugin.zonedSchedule(
          id: any(named: 'id'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          scheduledDate: any(named: 'scheduledDate'),
          notificationDetails: any(named: 'notificationDetails'),
          androidScheduleMode: any(named: 'androidScheduleMode'),
          matchDateTimeComponents: any(named: 'matchDateTimeComponents'),
          payload: any(named: 'payload'),
        ),
      );
    });
  });

  group('cancelNotification', () {
    test('Should cancel the correct notification', () async {
      SharedPreferences.setMockInitialValues({'notifications_enabled': true});

      await notificationService.scheduleReminder(
        id: 'movie_cancel',
        title: 'Cancel Movie',
        body: 'Cancel reminder',
        date: DateTime.now().add(const Duration(days: 1)),
      );

      final scheduleVerification = verify(
        () => plugin.zonedSchedule(
          id: captureAny(named: 'id'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          scheduledDate: any(named: 'scheduledDate'),
          notificationDetails: any(named: 'notificationDetails'),
          androidScheduleMode: any(named: 'androidScheduleMode'),
          matchDateTimeComponents: any(named: 'matchDateTimeComponents'),
          payload: any(named: 'payload'),
        ),
      );

      final scheduledId = scheduleVerification.captured.single as int;

      await notificationService.cancelNotification('movie_cancel');

      verify(() => plugin.cancel(id: scheduledId)).called(1);
    });
  });

  group('cancelAllNotifications', () {
    test('Should cancel all scheduled notifications', () async {
      await notificationService.cancelAllNotifications();

      verify(() => plugin.cancelAll()).called(1);
    });
  });
}
