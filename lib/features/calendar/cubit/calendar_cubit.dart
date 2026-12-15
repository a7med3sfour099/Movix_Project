import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/core/services/notification_service.dart';
import 'package:movixapp/features/calendar/data/reminder_item.dart';
import 'package:movixapp/features/profile/data/profile_database.dart';

import 'calendar_state.dart';

class CalendarCubit extends Cubit<CalendarState> {
  CalendarCubit({
    ProfileDatabase? database,
    NotificationService? notifications,
    FirebaseAuth? firebaseAuth,
    Stream<User?>? authStateChanges,
  }) : _database = database ?? ProfileDatabase(),
       _notifications = notifications ?? NotificationService.instance,
       _auth = firebaseAuth ?? FirebaseAuth.instance,
       super(
         CalendarState(
           selectedDate: DateTime.now(),
           currentMonth: DateTime(DateTime.now().year, DateTime.now().month, 1),
           reminders: const [],
         ),
       ) {
    _authSubscription = (authStateChanges ?? _auth.authStateChanges()).listen((
      user,
    ) {
      unawaited(_handleAuthChange(user));
    });
  }

  final ProfileDatabase _database;
  final NotificationService _notifications;
  final FirebaseAuth _auth;

  late final StreamSubscription<User?> _authSubscription;

  Future<void> _mutationQueue = Future.value();

  int _authGeneration = 0;
  String? _loadedUserId;

  Future<void> _handleAuthChange(User? user) async {
    final generation = ++_authGeneration;
    _loadedUserId = null;

    if (user == null) {
      emit(state.copyWith(reminders: const []));

      try {
        await _notifications.cancelAllNotifications();
      } catch (_) {}

      return;
    }

    try {
      var notificationSyncFailed = false;

      try {
        await _notifications.cancelAllNotifications();
      } catch (_) {
        notificationSyncFailed = true;
      }

      if (!_isCurrentUser(user.uid, generation)) return;

      final reminders = await _database.getReminders(user.uid);

      if (!_isCurrentUser(user.uid, generation)) return;

      reminders.sort((a, b) => a.date.compareTo(b.date));

      _loadedUserId = user.uid;
      emit(state.copyWith(reminders: reminders));

      for (final reminder in reminders) {
        if (!_isCurrentUser(user.uid, generation)) return;
        if (!reminder.isEnabled) continue;

        try {
          // NotificationService checks both the saved app preference
          // and the operating system permission before scheduling.
          await _scheduleReminder(reminder);
        } catch (_) {
          notificationSyncFailed = true;
        }
      }

      if (notificationSyncFailed && _isCurrentUser(user.uid, generation)) {
        _setError(CalendarErrorMessage.remindersLoadedWithNotificationErrors);
      }
    } catch (_) {
      if (_isCurrentUser(user.uid, generation)) {
        _setError(CalendarErrorMessage.failedToLoadReminders);
      }
    }
  }

  bool _isCurrentUser(String userId, int generation) {
    return !isClosed &&
        generation == _authGeneration &&
        _auth.currentUser?.uid == userId;
  }

  Future<void> _persistAndSync(
    String userId,
    List<ReminderItem> reminders, {
    ReminderItem? changedReminder,
    String? removedReminderId,
  }) async {
    reminders.sort((a, b) => a.date.compareTo(b.date));

    // Always save reminders, regardless of notification settings.
    await _database.saveReminders(userId, reminders);

    if (isClosed ||
        _auth.currentUser?.uid != userId ||
        _loadedUserId != userId) {
      return;
    }

    emit(state.copyWith(reminders: reminders));

    try {
      if (removedReminderId != null) {
        await _notifications.cancelNotification(removedReminderId);
        return;
      }

      if (changedReminder == null) return;

      if (!changedReminder.isEnabled) {
        await _notifications.cancelNotification(changedReminder.id);
        return;
      }

      // Never request permission or enable notifications from Calendar.
      // The user must enable notifications explicitly from Settings.
      final canNotify = await _notifications.canSendNotifications();

      if (!canNotify) {
        _setError(CalendarErrorMessage.notificationPermissionNotGranted);
        return;
      }

      if (isClosed || _auth.currentUser?.uid != userId) return;

      await _scheduleReminder(changedReminder);
    } catch (_) {
      _setError(CalendarErrorMessage.notificationUpdateFailed);
    }
  }

  Future<void> _scheduleReminder(ReminderItem reminder) {
    return _notifications.scheduleReminder(
      id: reminder.id,
      title: reminder.title,
      body: reminder.subtitle,
      date: reminder.date,
      repeat: reminder.repeat,
      posterUrl: reminder.posterUrl,
      mediaId: reminder.mediaId,
      mediaType: reminder.mediaType,
    );
  }

  Future<bool> _enqueue(Future<void> Function(String userId) action) {
    final userId = _auth.currentUser?.uid;

    if (userId == null) {
      _setError(CalendarErrorMessage.signInRequired);
      return Future.value(false);
    }

    final result = _mutationQueue.then((_) async {
      try {
        if (isClosed ||
            _auth.currentUser?.uid != userId ||
            _loadedUserId != userId) {
          throw StateError('User changed or reminders are still loading.');
        }

        await action(userId);
        return true;
      } catch (_) {
        _setError(CalendarErrorMessage.failedToSaveReminder);
        return false;
      }
    });

    _mutationQueue = result.then<void>((_) {});
    return result;
  }

  void _setError(CalendarErrorMessage message) {
    if (!isClosed) {
      emit(state.copyWith(error: message));
    }
  }

  void clearError() {
    emit(state.copyWith(clearError: true));
  }

  void selectDate(DateTime date) {
    emit(state.copyWith(selectedDate: date));
  }

  void nextMonth() {
    final next = DateTime(
      state.currentMonth.year,
      state.currentMonth.month + 1,
      1,
    );

    emit(state.copyWith(currentMonth: next));
  }

  void previousMonth() {
    final previous = DateTime(
      state.currentMonth.year,
      state.currentMonth.month - 1,
      1,
    );

    emit(state.copyWith(currentMonth: previous));
  }

  Future<bool> addReminder(ReminderItem item) {
    return _enqueue((userId) async {
      final alreadyExists = state.reminders.any(
        (reminder) => reminder.id == item.id,
      );

      if (alreadyExists) {
        throw StateError('Reminder already exists.');
      }

      final updated = [...state.reminders, item];

      await _persistAndSync(
        userId,
        updated,
        changedReminder: item,
      );
    });
  }

  Future<bool> updateReminder(ReminderItem item) {
    return _enqueue((userId) async {
      final index = state.reminders.indexWhere(
        (reminder) => reminder.id == item.id,
      );

      if (index == -1) {
        throw StateError('Reminder not found.');
      }

      final updated = [...state.reminders];
      updated[index] = item;

      await _persistAndSync(
        userId,
        updated,
        changedReminder: item,
      );
    });
  }

  Future<bool> setReminderEnabled(String id, bool enabled) {
    return _enqueue((userId) async {
      final index = state.reminders.indexWhere((item) => item.id == id);

      if (index == -1) {
        throw StateError('Reminder not found.');
      }

      final changedReminder = state.reminders[index].copyWith(
        isEnabled: enabled,
      );

      final updated = [...state.reminders];
      updated[index] = changedReminder;

      await _persistAndSync(
        userId,
        updated,
        changedReminder: changedReminder,
      );
    });
  }

  Future<bool> removeReminder(String id) {
    return _enqueue((userId) async {
      final exists = state.reminders.any((reminder) => reminder.id == id);

      if (!exists) {
        throw StateError('Reminder not found.');
      }

      final updated = state.reminders.where((item) => item.id != id).toList();

      await _persistAndSync(userId, updated, removedReminderId: id);
    });
  }

  @override
  Future<void> close() async {
    await _authSubscription.cancel();
    await super.close();
  }
}
