import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/core/services/notification_service.dart';
import 'package:movixapp/features/profile/data/profile_database.dart';

class SettingsCubit extends Cubit<bool> {
  SettingsCubit({
    NotificationService? notificationService,
    ProfileDatabase? database,
    FirebaseAuth? firebaseAuth,
  }) : _notificationService =
           notificationService ?? NotificationService.instance,
       _database = database ?? ProfileDatabase(),
       _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
       super(false) {
    _loadNotificationSetting();
  }

  final NotificationService _notificationService;
  final ProfileDatabase _database;
  final FirebaseAuth _firebaseAuth;

  int _toggleGeneration = 0;

  Future<void> _loadNotificationSetting() async {
    final generation = _toggleGeneration;

    try {
      final isEnabled = await _notificationService.areNotificationsEnabled();

      if (!isClosed && generation == _toggleGeneration) {
        emit(isEnabled);
      }
    } catch (error, stackTrace) {
      debugPrint('Failed to load notification setting: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> toggleNotifications(bool value) async {
    final generation = ++_toggleGeneration;

    try {
      await _notificationService.setNotificationsEnabled(value);

      if (isClosed || generation != _toggleGeneration) return;

      emit(value);
    } catch (error, stackTrace) {
      debugPrint('Failed to update notification setting: $error');
      debugPrintStack(stackTrace: stackTrace);

      try {
        final savedValue = await _notificationService.areNotificationsEnabled();

        if (!isClosed && generation == _toggleGeneration) {
          emit(savedValue);
        }
      } catch (readError) {
        debugPrint('Failed to reload notification setting: $readError');
      }

      return;
    }

    if (!value) return;

    bool permissionGranted;

    try {
      permissionGranted = await _notificationService
          .requestNotificationPermission();
    } catch (error, stackTrace) {
      debugPrint('Failed to request notification permission: $error');
      debugPrintStack(stackTrace: stackTrace);

      await _disableAfterPermissionFailure(generation);
      return;
    }

    if (isClosed || generation != _toggleGeneration) return;

    if (!permissionGranted) {
      debugPrint('Notification permission was not granted.');
      await _disableAfterPermissionFailure(generation);
      return;
    }

    try {
      await _restoreActiveReminders();
    } catch (error, stackTrace) {
      debugPrint('Failed to restore active reminders: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> _disableAfterPermissionFailure(int generation) async {
    if (isClosed || generation != _toggleGeneration) return;

    try {
      await _notificationService.setNotificationsEnabled(false);
    } catch (error, stackTrace) {
      debugPrint('Failed to reset notification preference: $error');
      debugPrintStack(stackTrace: stackTrace);
    }

    if (!isClosed && generation == _toggleGeneration) {
      emit(false);
    }
  }

  Future<void> _restoreActiveReminders() async {
    final userId = _firebaseAuth.currentUser?.uid;

    if (userId == null) return;

    final reminders = await _database.getReminders(userId);

    if (_firebaseAuth.currentUser?.uid != userId) return;

    for (final reminder in reminders) {
      if (!reminder.isEnabled) continue;

      if (_firebaseAuth.currentUser?.uid != userId) return;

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
}
