
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/core/services/notification_service.dart';
import 'package:movixapp/features/profile/data/profile_database.dart';

class SettingsCubit extends Cubit<bool> {
  SettingsCubit() : super(true) {
    _loadNotificationSetting();
  }

  final NotificationService _notificationService =
      NotificationService.instance;

  final ProfileDatabase _database = ProfileDatabase();

  Future<void> _loadNotificationSetting() async {
    try {
      final isEnabled =
          await _notificationService.areNotificationsEnabled();

      if (!isClosed) {
        emit(isEnabled);
      }
    } catch (_) {}
  }

  Future<void> toggleNotifications(bool value) async {
    try {
      await _notificationService.setNotificationsEnabled(value);

      if (value) {
        await _restoreActiveReminders();
      }

      if (!isClosed) {
        emit(value);
      }
    } catch (_) {
      // Keep the current state if the operation fails.
    }
  }

  Future<void> _restoreActiveReminders() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;

    if (userId == null) return;

    final reminders = await _database.getReminders(userId);

    // Make sure the same user is still signed in.
    if (FirebaseAuth.instance.currentUser?.uid != userId) return;

    for (final reminder in reminders) {
      if (!reminder.isEnabled) continue;

      if (FirebaseAuth.instance.currentUser?.uid != userId) return;

      try {
        await _notificationService.scheduleReminder(
          id: reminder.id,
          title: reminder.title,
          body: reminder.subtitle,
          date: reminder.date,
          repeat: reminder.repeat,
          posterUrl: reminder.posterUrl,
        );
      } catch (_) {}
    }
  }
}
