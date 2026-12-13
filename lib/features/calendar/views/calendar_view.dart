
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/Widgets/custom_elevated_button.dart';
import 'package:movixapp/Widgets/custom_text.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/features/auth/widgets/custom_auth_appbar.dart';
import 'package:movixapp/features/auth/widgets/custom_snackbar.dart';
import 'package:movixapp/features/calendar/cubit/calendar_cubit.dart';
import 'package:movixapp/features/calendar/cubit/calendar_state.dart';
import 'package:movixapp/features/calendar/data/calendar_helpers.dart';
import 'package:movixapp/features/calendar/views/add_reminder_view.dart';
import 'package:movixapp/features/calendar/widgets/calendar_month_card.dart';
import 'package:movixapp/features/calendar/widgets/reminder_list_section.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class CalendarView extends StatelessWidget {
  const CalendarView({super.key, this.cubit});

  final CalendarCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final primaryColor = theme.colorScheme.primary;
    final badgeBackground = isDark
        ? AppColors.quaternary
        : LightColors.inputSurface;

    final badgeBorder = isDark
        ? AppColors.border
        : LightColors.border;

    final child = Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: BlocConsumer<CalendarCubit, CalendarState>(
          listenWhen: (previous, current) =>
              current.error != null && current.error != previous.error,
          listener: (context, state) {
            if (state.error == null) return;

            final message = switch (state.error!) {
              CalendarErrorMessage.remindersLoadedWithNotificationErrors =>
                l10n.remindersLoadedWithNotificationErrors,
              CalendarErrorMessage.failedToLoadReminders =>
                l10n.failedToLoadReminders,
              CalendarErrorMessage.notificationPermissionNotGranted =>
                l10n.notificationPermissionNotGranted,
              CalendarErrorMessage.notificationUpdateFailed =>
                l10n.notificationUpdateFailed,
              CalendarErrorMessage.signInRequired => l10n.signInRequired,
              CalendarErrorMessage.failedToSaveReminder =>
                l10n.failedToSaveReminder,
            };

            showCustomSnackBar(
              context,
              message: message,
              isError: true,
            );

            context.read<CalendarCubit>().clearError();
          },
          builder: (context, state) {
            final cubit = context.read<CalendarCubit>();

            final reminderDays = CalendarHelpers.calculateReminderDays(
              state.currentMonth,
              state.reminders,
            );

            return Column(
              children: [
                // App Bar
                CustomAppbar(title: l10n.calendar, back: true),
                const Gap(16),

                // Body content
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      CalendarMonthCard(
                        currentMonth: state.currentMonth,
                        selectedDate: state.selectedDate,
                        reminderDays: reminderDays,
                        onSelectDate: (date) => cubit.selectDate(date),
                        onPreviousMonth: () => cubit.previousMonth(),
                        onNextMonth: () => cubit.nextMonth(),
                      ),
                      const Gap(24),

                      // Scheduled Queue Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            text: l10n.scheduledQueue,
                            size: 12,
                            weight: FontWeight.bold,
                            color: isDark
                                ? AppColors.subtleText
                                : LightColors.subtleText,
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: badgeBackground,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: badgeBorder),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: primaryColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const Gap(6),
                                CustomText(
                                  text: l10n.remindersScheduled(
                                    state.reminders.length,
                                  ),
                                  size: 11,
                                  weight: FontWeight.w600,
                                  color: primaryColor,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Gap(16),

                      // Reminder List
                      ReminderListSection(
                        reminders: state.reminders,
                        cubit: cubit,
                      ),
                      const Gap(16),
                    ],
                  ),
                ),

                // Add Reminder Button
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: CustomElevatedbutton(
                    text: l10n.addReminder,
                    backgroundColor: primaryColor,
                    isLoading: false,
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => AddReminderView(
                          calendarCubit: cubit,
                        ),
                      );
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Symbols.notification_add,
                          size: 22,
                          color: isDark ? AppColors.darkSurface : Colors.white,
                        ),
                        const Gap(8),
                        CustomText(
                          text: l10n.addReminder,
                          size: 16,
                          weight: FontWeight.bold,
                          color: isDark ? AppColors.darkSurface : Colors.white,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );

    return cubit == null
        ? BlocProvider(
            create: (_) => CalendarCubit(),
            child: child,
          )
        : BlocProvider<CalendarCubit>.value(
            value: cubit!,
            child: child,
          );
  }
}
