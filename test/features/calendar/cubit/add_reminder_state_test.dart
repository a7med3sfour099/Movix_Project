import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/features/calendar/cubit/add_reminder_state.dart';
import 'package:movixapp/features/search/data/search_filters.dart';

void main() {
  group('AddReminderState', () {
    test('uses initial defaults', () {
      const state = AddReminderState();

      expect(state.type, SearchType.movies);
      expect(state.searchQuery, '');
      expect(state.isSearching, isFalse);
      expect(state.searchResults, isEmpty);
      expect(state.selectedMedia, isNull);
      expect(state.repeat, 'none');
      expect(state.isSaving, isFalse);
    });

    test('copyWith changes values and can clear nullable selections', () {
      const state = AddReminderState(
        searchQuery: 'Batman',
        selectedDate: null,
        selectedTime: TimeOfDay(hour: 20, minute: 30),
        error: NetworkException(),
      );

      final updated = state.copyWith(
        type: SearchType.tv,
        searchQuery: 'The Office',
        selectedTime: const TimeOfDay(hour: 19, minute: 15),
        clearError: true,
        clearSelectedMedia: true,
      );

      expect(updated.type, SearchType.tv);
      expect(updated.searchQuery, 'The Office');
      expect(updated.selectedTime, const TimeOfDay(hour: 19, minute: 15));
      expect(updated.selectedMedia, isNull);
      expect(updated.error, isNull);
    });
  });
}
