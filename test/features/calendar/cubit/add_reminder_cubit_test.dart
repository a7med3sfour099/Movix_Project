import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/calendar/cubit/add_reminder_cubit.dart';
import 'package:movixapp/features/calendar/cubit/add_reminder_state.dart';
import 'package:movixapp/features/calendar/cubit/calendar_cubit.dart';
import 'package:movixapp/features/calendar/data/reminder_item.dart';
import 'package:movixapp/features/search/data/search_api.dart';
import 'package:movixapp/features/search/data/search_filters.dart';
import 'package:movixapp/features/search/data/search_result.dart';

class MockSearchApi extends Mock implements SearchApi {}

class MockCalendarCubit extends Mock implements CalendarCubit {}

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

  late MockSearchApi searchApi;

  const searchResult = SearchResult(
    id: 8,
    type: 'movie',
    title: 'Test Film',
    date: '2026-01-01',
    year: 2026,
    rating: 7.5,
    genreIds: [],
  );

  setUp(() {
    searchApi = MockSearchApi();
  });

  group('AddReminderCubit', () {
    test('starts with movie search and empty form', () async {
      final cubit = AddReminderCubit(searchApi: searchApi);

      expect(cubit.state.type, SearchType.movies);
      expect(cubit.state.reminderTitle, '');
      expect(cubit.state.selectedDate, isNull);
      expect(cubit.state.selectedTime, isNull);
      await cubit.close();
    });

    test('loads initial reminder values in edit mode', () async {
      final initialItem = ReminderItem(
        id: 'existing',
        category: 'TV SHOW',
        title: 'Series',
        subtitle: 'Existing reminder',
        time: '12:05 AM',
        posterUrl: '',
        date: DateTime(2026, 8, 4),
        repeat: 'weekly',
        mediaType: 'tv',
      );
      final cubit = AddReminderCubit(
        initialItem: initialItem,
        searchApi: searchApi,
      );

      expect(cubit.state.isEditing, isTrue);
      expect(cubit.state.type, SearchType.tv);
      expect(cubit.state.reminderTitle, 'Series');
      expect(cubit.state.selectedTime, const TimeOfDay(hour: 0, minute: 5));
      expect(cubit.state.repeat, 'weekly');
      await cubit.close();
    });

    test('selectType repeats search using the new type', () async {
      const tvResult = SearchResult(
        id: 99,
        type: 'tv',
        title: 'Dune: Prophecy',
        date: '2024-11-17',
        year: 2024,
        rating: 7.5,
        genreIds: [],
      );

      when(
        () => searchApi.search('Dune', SearchType.tv, maxPages: 1),
      ).thenAnswer((_) async => const Success([tvResult]));

      final cubit = AddReminderCubit(searchApi: searchApi);

      cubit.searchController.text = 'Dune';
      cubit.onSearchChanged('Dune');

      final resultsFuture = cubit.stream.firstWhere(
        (state) => state.searchResults.isNotEmpty,
      );

      cubit.selectType(SearchType.tv);

      final updatedState = await resultsFuture;

      expect(updatedState.type, SearchType.tv);
      expect(updatedState.searchQuery, 'Dune');
      expect(updatedState.searchResults, [tvResult]);
      expect(updatedState.isSearching, isFalse);

      expect(cubit.searchController.text, 'Dune');

      verify(
        () => searchApi.search('Dune', SearchType.tv, maxPages: 1),
      ).called(1);

      verifyNever(
        () => searchApi.search('Dune', SearchType.movies, maxPages: 1),
      );

      await cubit.close();
    });

    test('search publishes matching results', () async {
      when(
        () => searchApi.search('Dune', SearchType.movies, maxPages: 1),
      ).thenAnswer((_) async => const Success([searchResult]));
      final cubit = AddReminderCubit(searchApi: searchApi);

      await cubit.search(' Dune ');

      expect(cubit.state.searchQuery, 'Dune');
      expect(cubit.state.searchResults, [searchResult]);
      expect(cubit.state.isSearching, isFalse);
      await cubit.close();
    });

    test('selectMedia uses its title when the title field is empty', () async {
      final cubit = AddReminderCubit(searchApi: searchApi);

      cubit.selectMedia(searchResult);

      expect(cubit.state.selectedMedia, searchResult);
      expect(cubit.state.reminderTitle, 'Test Film');
      expect(cubit.titleController.text, 'Test Film');
      await cubit.close();
    });

    test('validates title, date, and time before saving', () async {
      final calendar = MockCalendarCubit();
      final cubit = AddReminderCubit(searchApi: searchApi);

      expect(await cubit.saveReminder(calendar), isFalse);
      expect(
        cubit.state.validationMessage,
        AddReminderValidationMessage.mediaOrTitleRequired,
      );

      cubit.updateTitle('Custom Reminder');
      expect(await cubit.saveReminder(calendar), isFalse);
      expect(
        cubit.state.validationMessage,
        AddReminderValidationMessage.dateRequired,
      );

      cubit.selectDate(DateTime(2026, 9, 2));
      expect(await cubit.saveReminder(calendar), isFalse);
      expect(
        cubit.state.validationMessage,
        AddReminderValidationMessage.timeRequired,
      );

      await cubit.close();
    });

    test('builds and submits a valid reminder', () async {
      final calendar = MockCalendarCubit();
      when(() => calendar.addReminder(any())).thenAnswer((_) async => true);
      final cubit = AddReminderCubit(searchApi: searchApi);
      cubit.updateTitle('  Custom Reminder  ');
      cubit.selectDate(DateTime(2026, 9, 2));
      cubit.selectTime(const TimeOfDay(hour: 20, minute: 5));
      cubit.selectRepeat('daily');

      final saved = await cubit.saveReminder(calendar);

      expect(saved, isTrue);
      final submitted =
          verify(() => calendar.addReminder(captureAny())).captured.single
              as ReminderItem;
      expect(submitted.title, 'Custom Reminder');
      expect(submitted.category, 'MOVIE PREMIERE');
      expect(submitted.time, '8:05 PM');
      expect(submitted.repeat, 'daily');
      expect(submitted.date, DateTime(2026, 9, 2, 20, 5));
      await cubit.close();
    });
  });
}
