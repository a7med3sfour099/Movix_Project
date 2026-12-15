import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/core/services/app_navigation_service.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._({FlutterLocalNotificationsPlugin? notifications})
    : _notifications = notifications ?? FlutterLocalNotificationsPlugin();

  static final NotificationService instance = NotificationService._();

  @visibleForTesting
  factory NotificationService.test({
    required FlutterLocalNotificationsPlugin notifications,
  }) {
    return NotificationService._(notifications: notifications);
  }

  final FlutterLocalNotificationsPlugin _notifications;

  static const String _channelId = 'movie_reminders';
  static const String _channelName = 'Movie Reminders';
  static const String _notificationsEnabledKey = 'notifications_enabled';

  bool _isInitialized = false;

  final Dio _imageDio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  // Initialization
  Future<void> initialize() async {
    if (_isInitialized) return;

    tz_data.initializeTimeZones();

    final timezoneInfo = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timezoneInfo.identifier));

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    // Do not request permission during app startup.
    // Permission should only be requested after an explicit user action.
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initializationSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );

    await _notifications.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (response) {
        AppNavigationService.instance.handleNotificationPayload(
          response.payload,
        );
      },
    );

    final launchDetails = await _notifications
        .getNotificationAppLaunchDetails();

    if (launchDetails?.didNotificationLaunchApp == true) {
      AppNavigationService.instance.handleNotificationPayload(
        launchDetails?.notificationResponse?.payload,
      );
    }

    _isInitialized = true;
  }

  // App preference

  /// Returns the user's saved preference inside the app.
  ///
  /// This does NOT represent the operating system permission.
  Future<bool> areNotificationsEnabled() async {
    final preferences = await SharedPreferences.getInstance();

    return preferences.getBool(_notificationsEnabledKey) ?? false;
  }

  /// Saves the user's preference inside the app.
  ///
  /// Disabling notifications also cancels scheduled notifications.
  /// Reminder records in SQLite are not affected.
  Future<void> setNotificationsEnabled(bool enabled) async {
    final preferences = await SharedPreferences.getInstance();

    final saved = await preferences.setBool(_notificationsEnabledKey, enabled);

    if (!saved) {
      throw Exception('Failed to save notification preference.');
    }

    if (!enabled) {
      await cancelAllNotifications();
    }
  }

  // Operating system permission

  /// Checks the actual notification permission granted by the OS.
  Future<bool> isNotificationPermissionGranted() async {
    await initialize();

    if (Platform.isAndroid) {
      final androidPlugin = _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();

      return await androidPlugin?.areNotificationsEnabled() ?? false;
    }

    if (Platform.isIOS) {
      final iosPlugin = _notifications
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();

      final permissions = await iosPlugin?.checkPermissions();

      return permissions?.isEnabled ?? false;
    }

    if (Platform.isMacOS) {
      final macOSPlugin = _notifications
          .resolvePlatformSpecificImplementation<
            MacOSFlutterLocalNotificationsPlugin
          >();

      final permissions = await macOSPlugin?.checkPermissions();

      return permissions?.isEnabled ?? false;
    }

    return true;
  }

  /// Requests notification permission after an explicit user action.
  Future<bool> requestNotificationPermission() async {
    await initialize();

    if (Platform.isAndroid) {
      final androidPlugin = _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();

      if (androidPlugin == null) return false;

      final isGranted = await androidPlugin.areNotificationsEnabled() ?? false;

      if (isGranted) return true;

      await androidPlugin.requestNotificationsPermission();

      return isNotificationPermissionGranted();
    }

    if (Platform.isIOS) {
      final iosPlugin = _notifications
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();

      if (iosPlugin == null) return false;

      await iosPlugin.requestPermissions(alert: true, badge: true, sound: true);

      return isNotificationPermissionGranted();
    }

    if (Platform.isMacOS) {
      final macOSPlugin = _notifications
          .resolvePlatformSpecificImplementation<
            MacOSFlutterLocalNotificationsPlugin
          >();

      if (macOSPlugin == null) return false;

      await macOSPlugin.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );

      return isNotificationPermissionGranted();
    }

    return true;
  }

  /// Opens the operating system notification settings for this app.
  ///
  /// On Android, the plugin opens the app notification settings screen.
  Future<bool> openAppNotificationSettings() async {
    await initialize();

    return await _notifications.openAppNotificationSettings() ?? false;
  }

  /// Checks both the app preference and OS permission.
  Future<bool> canSendNotifications() async {
    final preferenceEnabled = await areNotificationsEnabled();

    if (!preferenceEnabled) return false;

    return isNotificationPermissionGranted();
  }

  // Poster download
  Future<String?> _downloadPoster({
    required String id,
    required String posterUrl,
  }) async {
    final url = posterUrl.trim();

    if (url.isEmpty) return null;

    final uri = Uri.tryParse(url);

    if (uri == null ||
        (uri.scheme != 'https' && uri.scheme != 'http') ||
        uri.host.isEmpty) {
      return null;
    }

    try {
      final directory = await getApplicationSupportDirectory();

      final postersDirectory = Directory(
        p.join(directory.path, 'notification_posters'),
      );

      await postersDirectory.create(recursive: true);

      final cacheId = _generateNotificationId('$id|$url');

      final posterFile = File(p.join(postersDirectory.path, '$cacheId.img'));

      if (await posterFile.exists() && await posterFile.length() > 0) {
        return posterFile.path;
      }

      await _imageDio.download(
        url,
        posterFile.path,
        deleteOnError: true,
        options: Options(receiveTimeout: const Duration(seconds: 15)),
      );

      if (await posterFile.exists() && await posterFile.length() > 0) {
        return posterFile.path;
      }
    } catch (_) {}

    return null;
  }

  // Scheduling
  Future<void> scheduleReminder({
    required String id,
    required String title,
    required String body,
    required DateTime date,
    String repeat = 'none',
    String posterUrl = '',
    int? mediaId,
    String? mediaType,
  }) async {
    if (!await canSendNotifications()) return;

    await initialize();

    final notificationId = _generateNotificationId(id);

    final scheduledDate = _getScheduledDate(date, repeat);

    if (scheduledDate == null) {
      await cancelNotification(id);
      return;
    }

    DateTimeComponents? matchDateTimeComponents;

    switch (repeat) {
      case 'daily':
        matchDateTimeComponents = DateTimeComponents.time;
        break;

      case 'weekly':
        matchDateTimeComponents = DateTimeComponents.dayOfWeekAndTime;
        break;

      case 'none':
      default:
        matchDateTimeComponents = null;
    }

    final posterPath = await _downloadPoster(id: id, posterUrl: posterUrl);

    final bigPictureStyle = posterPath == null
        ? null
        : BigPictureStyleInformation(
            FilePathAndroidBitmap(posterPath),
            contentTitle: title,
            summaryText: body,
            hideExpandedLargeIcon: true,
          );

    final androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: 'Notifications for your movie reminders',
      importance: Importance.max,
      priority: Priority.high,
      color: AppColors.background,
      largeIcon: posterPath == null ? null : FilePathAndroidBitmap(posterPath),
      styleInformation: bigPictureStyle,
    );

    final notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: const DarwinNotificationDetails(),
    );

    // Permission may have been revoked while the poster was downloading.
    if (!await canSendNotifications()) return;

    final payload =
        mediaId != null && (mediaType == 'movie' || mediaType == 'tv')
        ? jsonEncode({'mediaId': mediaId, 'mediaType': mediaType})
        : null;

    await _notifications.zonedSchedule(
      id: notificationId,
      title: title,
      body: body,
      scheduledDate: scheduledDate,
      notificationDetails: notificationDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: matchDateTimeComponents,
      payload: payload,
    );
  }

  // Date calculation
  tz.TZDateTime? _getScheduledDate(DateTime date, String repeat) {
    final now = tz.TZDateTime.now(tz.local);

    var scheduledDate = tz.TZDateTime(
      tz.local,
      date.year,
      date.month,
      date.day,
      date.hour,
      date.minute,
    );

    switch (repeat) {
      case 'none':
        return scheduledDate.isAfter(now) ? scheduledDate : null;

      case 'daily':
        if (scheduledDate.isAfter(now)) {
          return scheduledDate;
        }

        scheduledDate = tz.TZDateTime(
          tz.local,
          now.year,
          now.month,
          now.day,
          date.hour,
          date.minute,
        );

        if (!scheduledDate.isAfter(now)) {
          scheduledDate = tz.TZDateTime(
            tz.local,
            now.year,
            now.month,
            now.day + 1,
            date.hour,
            date.minute,
          );
        }

        return scheduledDate;

      case 'weekly':
        if (scheduledDate.isAfter(now)) {
          return scheduledDate;
        }

        final daysUntilTarget = (date.weekday - now.weekday + 7) % 7;

        scheduledDate = tz.TZDateTime(
          tz.local,
          now.year,
          now.month,
          now.day + daysUntilTarget,
          date.hour,
          date.minute,
        );

        if (!scheduledDate.isAfter(now)) {
          scheduledDate = tz.TZDateTime(
            tz.local,
            now.year,
            now.month,
            now.day + daysUntilTarget + 7,
            date.hour,
            date.minute,
          );
        }

        return scheduledDate;

      default:
        return null;
    }
  }

  // Cancellation
  Future<void> cancelNotification(String id) async {
    await initialize();

    await _notifications.cancel(id: _generateNotificationId(id));
  }

  Future<void> cancelAllNotifications() async {
    await initialize();

    await _notifications.cancelAll();
  }

  // Notification ID
  int _generateNotificationId(String value) {
    var hash = 0x811c9dc5;

    for (final codeUnit in value.codeUnits) {
      hash ^= codeUnit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }

    return hash == 0 ? 1 : hash;
  }
}
