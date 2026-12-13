import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/Widgets/custom_elevated_button.dart';
import 'package:movixapp/Widgets/custom_text.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/core/localization/locale_cubit.dart';
import 'package:movixapp/core/network/app_exception_localizer.dart';
import 'package:movixapp/features/calendar/cubit/add_reminder_cubit.dart';
import 'package:movixapp/features/calendar/cubit/add_reminder_state.dart';
import 'package:movixapp/features/calendar/cubit/calendar_cubit.dart';
import 'package:movixapp/features/calendar/data/reminder_item.dart';
import 'package:movixapp/features/calendar/widgets/reminder_form_header.dart';
import 'package:movixapp/features/calendar/widgets/reminder_search_section.dart';
import 'package:movixapp/features/calendar/widgets/reminder_type_card.dart';
import 'package:movixapp/features/calendar/widgets/schedule_picker_card.dart';
import 'package:movixapp/features/search/data/search_filters.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class AddReminderView extends StatelessWidget {
  final CalendarCubit calendarCubit;
  final ReminderItem? initialItem;

  const AddReminderView({
    super.key,
    required this.calendarCubit,
    this.initialItem,
    this.cubit,
  });

  final AddReminderCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final child = Container(
      decoration: const BoxDecoration(
        color: AppColors.quaternary,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
        left: 18,
        right: 18,
        top: 20,
      ),
      child: SingleChildScrollView(
        child: _ReminderForm(calendarCubit: calendarCubit),
      ),
    );
    return cubit == null
        ? BlocProvider(
            create: (context) => AddReminderCubit(
              initialItem: initialItem,
              languageCode: () =>
                  context.read<LocaleCubit>().state.languageCode,
            ),
            child: child,
          )
        : BlocProvider<AddReminderCubit>.value(value: cubit!, child: child);
  }
}

class _ReminderForm extends StatelessWidget {
  final CalendarCubit calendarCubit;

  const _ReminderForm({required this.calendarCubit});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AddReminderCubit, AddReminderState>(
      listenWhen: (previous, current) =>
          (current.error != null && current.error != previous.error) ||
          (current.validationMessage != null &&
              current.validationMessage != previous.validationMessage),
      listener: (context, state) {
        final l10n = AppLocalizations.of(context)!;
        if (state.error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppExceptionLocalizer.getMessage(l10n, state.error!),
              ),
            ),
          );
          context.read<AddReminderCubit>().clearError();
        }
        if (state.validationMessage != null) {
          final message = switch (state.validationMessage!) {
            AddReminderValidationMessage.mediaOrTitleRequired =>
              l10n.selectMediaOrEnterTitle,
            AddReminderValidationMessage.dateRequired => l10n.pleaseSelectDate,
            AddReminderValidationMessage.timeRequired => l10n.pleaseSelectTime,
            AddReminderValidationMessage.saveFailed =>
              l10n.failedToSaveReminder,
          };

          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(message)));

          context.read<AddReminderCubit>().clearValidationMessage();
        }
      },
      // Typing in the search box must NOT rebuild the whole sheet.
      // The search part has its own BlocBuilder (_SearchSection).
      buildWhen: (previous, current) =>
          previous.type != current.type ||
          previous.selectedDate != current.selectedDate ||
          previous.selectedTime != current.selectedTime ||
          previous.repeat != current.repeat ||
          previous.isEditing != current.isEditing ||
          previous.isSaving != current.isSaving,
      builder: (context, state) {
        final l10n = AppLocalizations.of(context)!;
        final cubit = context.read<AddReminderCubit>();

        final formattedDate = state.selectedDate != null
            ? MaterialLocalizations.of(
                context,
              ).formatMediumDate(state.selectedDate!)
            : l10n.enterDate;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            ReminderFormHeader(isEditing: state.isEditing),
            const Gap(20),
            const Divider(color: AppColors.border),
            const Gap(16),

            // Reminder Type
            CustomText(
              text: l10n.reminderType,
              size: 14,
              weight: FontWeight.bold,
              color: Colors.white,
            ),
            const Gap(10),
            Row(
              children: [
                Expanded(
                  child: ReminderTypeCard(
                    icon: Symbols.local_activity,
                    title: l10n.movie,
                    isSelected: state.type == SearchType.movies,
                    onTap: () => cubit.selectType(SearchType.movies),
                  ),
                ),
                const Gap(12),
                Expanded(
                  child: ReminderTypeCard(
                    icon: Symbols.smart_display,
                    title: l10n.tvShow,
                    isSelected: state.type == SearchType.tv,
                    onTap: () => cubit.selectType(SearchType.tv),
                  ),
                ),
              ],
            ),
            const Gap(20),

            CustomText(
              text: state.type == SearchType.movies
                  ? l10n.selectMovie
                  : l10n.selectShow,
              size: 14,
              weight: FontWeight.bold,
              color: Colors.white,
            ),
            const Gap(10),
            const ReminderSearchSection(),
            const Gap(20),

            // Reminder Title
            CustomText(
              text: l10n.reminderTitle,
              size: 14,
              weight: FontWeight.bold,
              color: Colors.white,
            ),
            const Gap(10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: const Color(0xFF13221C),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF23352E)),
              ),
              child: TextField(
                controller: cubit.titleController,
                onChanged: (val) => cubit.updateTitle(val),
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: InputDecoration(
                  hintText: l10n.enterTitle,
                  hintStyle: TextStyle(color: Color(0xFF5C6C66), fontSize: 14),
                  border: InputBorder.none,
                ),
              ),
            ),
            const Gap(20),

            // Reminder Schedule
            CustomText(
              text: l10n.reminderSchedule,
              size: 14,
              weight: FontWeight.bold,
              color: Colors.white,
            ),
            const Gap(10),
            Row(
              children: [
                Expanded(
                  child: SchedulePickerCard(
                    text: formattedDate,
                    isSelected: state.selectedDate != null,
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: state.selectedDate ?? DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2030),
                        builder: (context, child) {
                          return Theme(
                            data: ThemeData.dark().copyWith(
                              colorScheme: const ColorScheme.dark(
                                primary: AppColors.primary,
                                onPrimary: AppColors.darkSurface,
                                surface: Color(0xFF13221C),
                                onSurface: Colors.white,
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (picked != null) {
                        cubit.selectDate(picked);
                      }
                    },
                  ),
                ),
                const Gap(12),
                Expanded(
                  child: SchedulePickerCard(
                    text: state.selectedTime != null
                        ? state.selectedTime!.format(context)
                        : l10n.enterTime,
                    isSelected: state.selectedTime != null,
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: state.selectedTime ?? TimeOfDay.now(),
                        builder: (context, child) {
                          return Theme(
                            data: ThemeData.dark().copyWith(
                              colorScheme: const ColorScheme.dark(
                                primary: AppColors.primary,
                                onPrimary: AppColors.darkSurface,
                                surface: Color(0xFF13221C),
                                onSurface: Colors.white,
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (picked != null) {
                        cubit.selectTime(picked);
                      }
                    },
                  ),
                ),
              ],
            ),
            const Gap(20),

            // Repeat Frequency
            CustomText(
              text: l10n.repeatFrequency,
              size: 14,
              weight: FontWeight.bold,
              color: Colors.white,
            ),
            const Gap(10),
            Row(
              children: [
                Expanded(
                  child: ReminderTypeCard(
                    icon: Symbols.event,
                    title: l10n.none,
                    isSelected: state.repeat == 'none',
                    onTap: () => cubit.selectRepeat('none'),
                  ),
                ),
                const Gap(8),
                Expanded(
                  child: ReminderTypeCard(
                    icon: Symbols.update,
                    title: l10n.daily,
                    isSelected: state.repeat == 'daily',
                    onTap: () => cubit.selectRepeat('daily'),
                  ),
                ),
                const Gap(8),
                Expanded(
                  child: ReminderTypeCard(
                    icon: Symbols.date_range,
                    title: l10n.weekly,
                    isSelected: state.repeat == 'weekly',
                    onTap: () => cubit.selectRepeat('weekly'),
                  ),
                ),
              ],
            ),
            const Gap(32),

            // Save Button
            CustomElevatedbutton(
              text: state.isEditing ? l10n.saveChanges : l10n.saveReminder,
              backgroundColor: AppColors.primary,
              isLoading: state.isSaving,
              onPressed: state.isSaving
                  ? null
                  : () async {
                      final success = await cubit.saveReminder(calendarCubit);

                      if (!context.mounted) return;

                      if (success) {
                        await Future.delayed(const Duration(milliseconds: 500));
                        if (!context.mounted) return;
                        Navigator.of(context).pop();
                      }
                    },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Symbols.notification_add,
                    size: 20,
                    color: AppColors.darkSurface,
                  ),
                  const Gap(8),
                  CustomText(
                    text: state.isEditing
                        ? l10n.saveChanges
                        : l10n.saveReminder,
                    size: 16,
                    weight: FontWeight.bold,
                    color: AppColors.darkSurface,
                  ),
                ],
              ),
            ),
            const Gap(12),
          ],
        );
      },
    );
  }
}
