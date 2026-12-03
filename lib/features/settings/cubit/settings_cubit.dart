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
       super(true) {
    _loadNotificationSetting();
  }

  final NotificationService _notificationService;
  final ProfileDatabase _database;
  final FirebaseAuth _firebaseAuth;

  int _toggleGeneration = 0;

  Future<void> _loadNotificationSetting() async {
    try {
      final isEnabled = await _notificationService.areNotificationsEnabled();

      if (!isClosed) {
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

    if (value) {
      try {
        final permissionGranted = await _notificationService
            .requestNotificationPermission();

        if (!permissionGranted) {
          debugPrint('Notification permission was not granted.');
          return;
        }
        await _restoreActiveReminders();
      } catch (error, stackTrace) {
        debugPrint('Failed to restore active reminders: $error');
        debugPrintStack(stackTrace: stackTrace);
      }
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
