import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/core/services/notification_service.dart';
import 'package:movixapp/features/profile/data/profile_database.dart';

enum NotificationToggleResult { enabled, disabled, permissionDenied, failed }

class SettingsCubit extends Cubit<bool> {
  late final AppLifecycleListener _lifecycleListener;
  SettingsCubit({
    NotificationService? notificationService,
    ProfileDatabase? database,
    FirebaseAuth? firebaseAuth,
  }) : _notificationService =
           notificationService ?? NotificationService.instance,
       _database = database ?? ProfileDatabase(),
       _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
       super(false) {
    _lifecycleListener = AppLifecycleListener(
      onResume: () {
        unawaited(refreshNotificationSetting());
      },
    );

    _loadNotificationSetting();
  }

  final NotificationService _notificationService;
  final ProfileDatabase _database;
  final FirebaseAuth _firebaseAuth;

  int _toggleGeneration = 0;

  Future<void> _loadNotificationSetting() async {
    await refreshNotificationSetting();
  }

  /// Refreshes the switch using both app preference and OS permission.
  Future<void> refreshNotificationSetting() async {
    final generation = _toggleGeneration;

    try {
      final results = await Future.wait([
        _notificationService.areNotificationsEnabled(),
        _notificationService.isNotificationPermissionGranted(),
      ]);

      if (isClosed || generation != _toggleGeneration) return;

      final appEnabled = results[0];
      final permissionGranted = results[1];

      emit(appEnabled && permissionGranted);
    } catch (error, stackTrace) {
      debugPrint('Failed to refresh notification setting: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<NotificationToggleResult> toggleNotifications(bool value) async {
    final generation = ++_toggleGeneration;

    try {
      if (!value) {
        await _notificationService.setNotificationsEnabled(false);

        if (isClosed || generation != _toggleGeneration) {
          return NotificationToggleResult.failed;
        }

        emit(false);
        return NotificationToggleResult.disabled;
      }

      // Check/request OS permission before enabling the app preference.
      final permissionGranted = await _notificationService
          .requestNotificationPermission();

      if (isClosed || generation != _toggleGeneration) {
        return NotificationToggleResult.failed;
      }

      if (!permissionGranted) {
        await _notificationService.setNotificationsEnabled(false);

        if (!isClosed && generation == _toggleGeneration) {
          emit(false);
        }

        return NotificationToggleResult.permissionDenied;
      }

      await _notificationService.setNotificationsEnabled(true);

      if (isClosed || generation != _toggleGeneration) {
        return NotificationToggleResult.failed;
      }

      emit(true);

      await _restoreActiveReminders();

      return NotificationToggleResult.enabled;
    } catch (error, stackTrace) {
      debugPrint('Failed to update notification setting: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (!isClosed && generation == _toggleGeneration) {
        try {
          final appEnabled = await _notificationService
              .areNotificationsEnabled();
          final permissionGranted = await _notificationService
              .isNotificationPermissionGranted();

          if (!isClosed && generation == _toggleGeneration) {
            emit(appEnabled && permissionGranted);
          }
        } catch (readError) {
          debugPrint('Failed to reload notification setting: $readError');
        }
      }

      return NotificationToggleResult.failed;
    }
  }

  /// Opens Android's notification settings for this application.
  Future<bool> openNotificationSettings() {
    return _notificationService.openAppNotificationSettings();
  }

  Future<void> _restoreActiveReminders() async {
    final userId = _firebaseAuth.currentUser?.uid;

    if (userId == null) return;

    final reminders = await _database.getReminders(userId);

    if (_firebaseAuth.currentUser?.uid != userId) return;

    for (final reminder in reminders) {
      if (isClosed || _firebaseAuth.currentUser?.uid != userId) return;

      if (!reminder.isEnabled) continue;

      try {
        await _notificationService.scheduleReminder(
          id: reminder.id,
          title: reminder.title,
          body: reminder.subtitle,
          date: reminder.date,
          repeat: reminder.repeat,
          posterUrl: reminder.posterUrl,
          mediaId: reminder.mediaId,
          mediaType: reminder.mediaType,
        );
      } catch (error) {
        debugPrint('Failed to restore reminder ${reminder.id}: $error');
      }
    }
  }

  @override
  Future<void> close() {
    _lifecycleListener.dispose();
    return super.close();
  }
}
