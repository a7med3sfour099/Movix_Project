import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/features/calendar/cubit/calendar_cubit.dart';
import 'package:movixapp/features/calendar/data/reminder_item.dart';
import 'package:movixapp/features/home/widgets/search_bar_field.dart';
import 'package:movixapp/features/search/data/search_api.dart';
import 'package:movixapp/features/search/data/search_filters.dart';
import 'package:movixapp/features/search/data/search_result.dart';
import 'add_reminder_state.dart';

class AddReminderCubit extends Cubit<AddReminderState> {
  final ReminderItem? initialItem;
  final TextEditingController titleController = TextEditingController();
  final TextEditingController searchController = TextEditingController();

  AddReminderCubit({
    this.initialItem,
    SearchApi? searchApi,
    String Function()? languageCode,
  }) : _searchApi = searchApi ?? SearchApi(languageCode: languageCode),
       super(const AddReminderState()) {
    if (initialItem != null) {
      titleController.text = initialItem!.title;
      final selectedMedia =
          initialItem!.mediaId != null && initialItem!.mediaType != null
          ? SearchResult(
              id: initialItem!.mediaId!,
              type: initialItem!.mediaType!,
              title: initialItem!.title,
              image: initialItem!.posterUrl.isNotEmpty
                  ? initialItem!.posterUrl
                  : null,
              date: '',
              rating: 0,
              genreIds: const [],
            )
          : null;
      TimeOfDay? parsedTime;
      try {
        final parts = initialItem!.time.split(' ');
        final hm = parts[0].split(':');
        int hour = int.parse(hm[0]);
        final minute = int.parse(hm[1]);
        if (parts.length > 1 && parts[1].toUpperCase() == 'PM' && hour < 12) {
          hour += 12;
        }
        if (parts.length > 1 && parts[1].toUpperCase() == 'AM' && hour == 12) {
          hour = 0;
        }
        parsedTime = TimeOfDay(hour: hour, minute: minute);
      } catch (_) {
        parsedTime = TimeOfDay.now();
      }

      emit(
        state.copyWith(
          isEditing: true,
          reminderTitle: initialItem!.title,
          selectedMedia: selectedMedia,
          selectedDate: initialItem!.date,
          selectedTime: parsedTime,
          repeat: initialItem!.repeat,
          type: initialItem!.category.contains('TV')
              ? SearchType.tv
              : SearchType.movies,
        ),
      );
    }
  }

  final SearchApi _searchApi;

  // Same idea as the main Search page: wait until the user stops typing.
  Timer? _debounce;
  int _requestId = 0;

  void selectType(SearchType type) {
    if (state.type == type) return;

    final query = state.searchQuery.trim();

    _debounce?.cancel();
    _requestId++;

    emit(
      state.copyWith(
        type: type,
        clearSelectedMedia: true,
        searchResults: const [],
        isSearching: query.isNotEmpty,
        searchQuery: query,
      ),
    );

    if (query.isNotEmpty) {
      search(query);
    }
  }

  void selectRepeat(String repeat) {
    emit(state.copyWith(repeat: repeat));
  }

  /// Called on every letter. Shows the loading effect right away, then
  /// calls the API only after the user stops typing ([searchDelay]).
  void onSearchChanged(String text) {
    _debounce?.cancel();
    final query = text.trim();

    if (query.isEmpty) {
      _requestId++; // ignore any answer that is still on its way
      emit(
        state.copyWith(
          searchQuery: '',
          searchResults: const [],
          isSearching: false,
        ),
      );
      return;
    }

    if (!state.isSearching || state.searchQuery != query) {
      emit(state.copyWith(searchQuery: query, isSearching: true));
    }
    _debounce = Timer(searchDelay, () => search(query));
  }

  /// Searches now (Enter key, or when the debounce is over).
  Future<void> search(String query) async {
    _debounce?.cancel();
    final q = query.trim();
    final id = ++_requestId;

    if (q.isEmpty) {
      emit(
        state.copyWith(
          searchQuery: '',
          searchResults: const [],
          isSearching: false,
        ),
      );
      return;
    }

    emit(state.copyWith(searchQuery: q, isSearching: true));
    final result = await _searchApi.search(q, state.type, maxPages: 1);
    if (id != _requestId || isClosed) return;

    result.when(
      success: (results) {
        emit(state.copyWith(searchResults: results, isSearching: false));
      },
      failure: (exception) {
        emit(
          state.copyWith(
            isSearching: false,
            error: exception,
            clearValidationMessage: true,
          ),
        );
      },
    );
  }

  void clearValidationMessage() {
    emit(state.copyWith(clearValidationMessage: true));
  }

  void selectMedia(SearchResult result) {
    _debounce?.cancel();
    _requestId++;
    if (titleController.text.isEmpty) {
      titleController.text = result.title;
      emit(
        state.copyWith(
          selectedMedia: result,
          reminderTitle: result.title,
          isSearching: false,
        ),
      );
    } else {
      emit(state.copyWith(selectedMedia: result, isSearching: false));
    }
  }

  /// Called after the error message was shown, so it is not shown again.
  void clearError() => emit(state.copyWith(clearError: true));

  void updateTitle(String title) {
    emit(state.copyWith(reminderTitle: title));
  }

  void selectDate(DateTime date) {
    emit(state.copyWith(selectedDate: date));
  }

  void selectTime(TimeOfDay time) {
    emit(state.copyWith(selectedTime: time));
  }

  Future<bool> saveReminder(CalendarCubit calendarCubit) async {
    if (state.isSaving) return false;
    if (state.selectedMedia == null && state.reminderTitle.trim().isEmpty) {
      emit(
        state.copyWith(
          validationMessage: AddReminderValidationMessage.mediaOrTitleRequired,
        ),
      );
      return false;
    }
    if (state.selectedDate == null) {
      emit(
        state.copyWith(
          validationMessage: AddReminderValidationMessage.dateRequired,
        ),
      );
      return false;
    }
    if (state.selectedTime == null) {
      emit(
        state.copyWith(
          validationMessage: AddReminderValidationMessage.timeRequired,
        ),
      );
      return false;
    }
    emit(state.copyWith(isSaving: true));

    try {
      final media = state.selectedMedia;
      final category = state.type == SearchType.movies
          ? 'MOVIE PREMIERE'
          : (media?.type == 'tv'
                ? 'TV SHOW'
                : (initialItem?.category ?? 'SHOW PREMIERE'));

      final title = state.reminderTitle.trim().isNotEmpty
          ? state.reminderTitle.trim()
          : (media?.title ?? (initialItem?.title ?? 'Scheduled Reminder'));

      final date = DateTime(
        state.selectedDate!.year,
        state.selectedDate!.month,
        state.selectedDate!.day,
        state.selectedTime!.hour,
        state.selectedTime!.minute,
      );

      final hour = state.selectedTime!.hourOfPeriod == 0
          ? 12
          : state.selectedTime!.hourOfPeriod;
      final minuteStr = state.selectedTime!.minute.toString().padLeft(2, '0');
      final periodStr = state.selectedTime!.period == DayPeriod.am
          ? 'AM'
          : 'PM';
      final timeStr = '$hour:$minuteStr $periodStr';

      final selectedType = state.type == SearchType.movies ? 'movie' : 'tv';
      final isSameMediaType = initialItem?.mediaType == selectedType;

      final reminder = ReminderItem(
        id: initialItem?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        category: category,
        title: title,
        subtitle: media != null
            ? 'Scheduled Premiere'
            : (initialItem?.subtitle ?? 'Custom Alert'),
        time: timeStr,
        posterUrl: media?.image ?? (initialItem?.posterUrl ?? ''),
        date: date,
        repeat: state.repeat,
        isEnabled: initialItem?.isEnabled ?? true,
        mediaId: media?.id ?? (isSameMediaType ? initialItem?.mediaId : null),
        mediaType:
            media?.type ?? (isSameMediaType ? initialItem?.mediaType : null),
      );

      final bool success = state.isEditing
          ? await calendarCubit.updateReminder(reminder)
          : await calendarCubit.addReminder(reminder);

      if (!success) {
        emit(
          state.copyWith(
            validationMessage: AddReminderValidationMessage.saveFailed,
          ),
        );
        emit(state.copyWith(isSaving: false));
        return false;
      }
      return true;
    } catch (_) {
      emit(
        state.copyWith(
          validationMessage: AddReminderValidationMessage.saveFailed,
        ),
      );
      emit(state.copyWith(isSaving: false));
      return false;
    }
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    titleController.dispose();
    searchController.dispose();
    return super.close();
  }
}
