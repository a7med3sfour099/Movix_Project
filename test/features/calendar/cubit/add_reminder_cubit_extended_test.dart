import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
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
  late MockSearchApi searchApi;

  setUpAll(() {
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
  });

  const movie = SearchResult(
    id: 8,
    type: 'movie',
    title: 'Test Film',
    date: '2026-01-01',
    year: 2026,
    rating: 7.5,
    genreIds: [],
  );

  const tvShow = SearchResult(
    id: 99,
    type: 'tv',
    title: 'Test Series',
    date: '2026-01-01',
    year: 2026,
    rating: 8,
    genreIds: [],
  );

  setUp(() {
    searchApi = MockSearchApi();
  });

  group('AddReminderCubit extended tests', () {
    test('search handles API failure', () async {
      const error = NetworkException(debugMessage: 'Network error');

      when(
        () => searchApi.search('Batman', SearchType.movies, maxPages: 1),
      ).thenAnswer((_) async => const Failure(error));

      final cubit = AddReminderCubit(searchApi: searchApi);

      await cubit.search('Batman');

      expect(cubit.state.isSearching, isFalse);
      expect(cubit.state.error, error);
      expect(cubit.state.searchResults, isEmpty);

      await cubit.close();
    });

    test('clearError removes error and validation message', () async {
      when(
        () => searchApi.search('Batman', SearchType.movies, maxPages: 1),
      ).thenAnswer((_) async => const Failure(NetworkException()));

      final cubit = AddReminderCubit(searchApi: searchApi);

      await cubit.search('Batman');
      expect(cubit.state.error, isNotNull);

      cubit.clearError();

      expect(cubit.state.error, isNull);
      expect(cubit.state.validationMessage, isNull);

      await cubit.close();
    });

    test('clearValidationMessage removes validation message', () async {
      final cubit = AddReminderCubit(searchApi: searchApi);
      final calendar = MockCalendarCubit();

      await cubit.saveReminder(calendar);

      expect(cubit.state.validationMessage, isNotNull);

      cubit.clearValidationMessage();

      expect(cubit.state.validationMessage, isNull);

      await cubit.close();
    });

    test('selectType clears selected media and previous results', () async {
      final cubit = AddReminderCubit(searchApi: searchApi);

      cubit.selectMedia(movie);
      expect(cubit.state.selectedMedia, movie);

      cubit.selectType(SearchType.tv);

      expect(cubit.state.type, SearchType.tv);
      expect(cubit.state.selectedMedia, isNull);
      expect(cubit.state.searchResults, isEmpty);

      await cubit.close();
    });

    test('selectMedia preserves an existing custom title', () async {
      final cubit = AddReminderCubit(searchApi: searchApi);

      cubit.titleController.text = 'My Custom Title';
      cubit.updateTitle('My Custom Title');

      cubit.selectMedia(movie);

      expect(cubit.state.selectedMedia, movie);
      expect(cubit.state.reminderTitle, 'My Custom Title');
      expect(cubit.titleController.text, 'My Custom Title');

      await cubit.close();
    });

    test('saveReminder updates existing reminder in edit mode', () async {
      final calendar = MockCalendarCubit();

      when(() => calendar.updateReminder(any())).thenAnswer((_) async => true);

      final initial = ReminderItem(
        id: 'existing-id',
        category: 'MOVIE PREMIERE',
        title: 'Old title',
        subtitle: 'Existing reminder',
        time: '7:00 PM',
        posterUrl: '',
        date: DateTime(2026, 9, 2),
        repeat: 'weekly',
        isEnabled: false,
      );

      final cubit = AddReminderCubit(
        initialItem: initial,
        searchApi: searchApi,
      );

      cubit.updateTitle('Updated title');

      final result = await cubit.saveReminder(calendar);

      expect(result, isTrue);

      final saved =
          verify(() => calendar.updateReminder(captureAny())).captured.single
              as ReminderItem;

      expect(saved.id, 'existing-id');
      expect(saved.title, 'Updated title');
      expect(saved.repeat, 'weekly');
      expect(saved.isEnabled, isFalse);

      verifyNever(() => calendar.addReminder(any()));

      await cubit.close();
    });

    test('saveReminder handles calendar save failure', () async {
      final calendar = MockCalendarCubit();

      when(() => calendar.addReminder(any())).thenAnswer((_) async => false);

      final cubit = AddReminderCubit(searchApi: searchApi);

      cubit.updateTitle('Reminder');
      cubit.selectDate(DateTime(2026, 9, 2));
      cubit.selectTime(const TimeOfDay(hour: 20, minute: 0));

      final result = await cubit.saveReminder(calendar);

      expect(result, isFalse);
      expect(
        cubit.state.validationMessage,
        AddReminderValidationMessage.saveFailed,
      );
      expect(cubit.state.isSaving, isFalse);

      await cubit.close();
    });

    test('selectType searches again using the new media type', () async {
      when(
        () => searchApi.search('Series', SearchType.tv, maxPages: 1),
      ).thenAnswer((_) async => const Success([tvShow]));

      final cubit = AddReminderCubit(searchApi: searchApi);

      cubit.onSearchChanged('Series');

      final resultFuture = cubit.stream.firstWhere(
        (state) => state.searchResults.isNotEmpty,
      );

      cubit.selectType(SearchType.tv);

      final resultState = await resultFuture;

      expect(resultState.type, SearchType.tv);
      expect(resultState.searchQuery, 'Series');
      expect(resultState.searchResults, [tvShow]);
      expect(resultState.isSearching, isFalse);

      verify(
        () => searchApi.search('Series', SearchType.tv, maxPages: 1),
      ).called(1);

      verifyNever(
        () => searchApi.search('Series', SearchType.movies, maxPages: 1),
      );

      await cubit.close();
    });
  });
}
