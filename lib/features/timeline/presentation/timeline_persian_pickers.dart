import 'package:flutter/material.dart';
import 'package:yadnegar/core/presentation/calendar_week_start_scope.dart';
import 'package:yadnegar/core/presentation/yadnegar_floating_menu_button.dart';
import 'package:yadnegar/core/presentation/persian_date_picker.dart';
import 'package:yadnegar/core/presentation/persian_date_range_picker.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';
import 'package:yadnegar/core/presentation/persian_datetime_selection.dart';
import 'package:yadnegar/core/presentation/persian_time_picker.dart';
import 'package:yadnegar/core/time/yadnegar_temporal_engine.dart';

class YadNegarDateTimePreset {
  const YadNegarDateTimePreset({
    required this.id,
    required this.label,
    required this.value,
    this.hasTime = true,
  });

  final String id;
  final String label;
  final DateTime value;
  final bool hasTime;
}

/// Shared date/time quick presets. Arithmetic is delegated to the domain
/// engine.
List<YadNegarDateTimePreset> buildYadNegarDateTimePresets({
  required DateTime now,
  required int firstWeekday,
  DateTime? preserveTimeFrom,
}) {
  const formatter = PersianDateTimeFormatter();
  final localNow = formatter.toDeviceLocal(now);
  final timeSource = formatter.toDeviceLocal(preserveTimeFrom ?? localNow);
  final todayLater = YadNegarTemporalEngine.todayLater(localNow);
  final oneHourLater = YadNegarTemporalEngine.oneHourLater(localNow);
  final oneDayLater = YadNegarTemporalEngine.oneDayLater(localNow);
  final tomorrow = YadNegarTemporalEngine.tomorrowAt(localNow, timeSource);
  final nextWeek = YadNegarTemporalEngine.nextWeekAt(
    localNow,
    firstWeekday,
    timeSource,
  );
  String label(String title, DateTime value) =>
      '$title (${formatter.weekdayName(value.weekday)}، '
      '${formatter.formatTime(value)})';

  return <YadNegarDateTimePreset>[
    YadNegarDateTimePreset(
      id: 'today-later',
      label: label('امروز بعداً', todayLater),
      value: todayLater,
    ),
    YadNegarDateTimePreset(
      id: 'one-hour-later',
      label: label('یک ساعت بعد', oneHourLater),
      value: oneHourLater,
    ),
    YadNegarDateTimePreset(
      id: 'one-day-later',
      label: label('یک روز بعد', oneDayLater),
      value: oneDayLater,
    ),
    YadNegarDateTimePreset(
      id: 'tomorrow',
      label: label('فردا', tomorrow),
      value: tomorrow,
    ),
    YadNegarDateTimePreset(
      id: 'next-week',
      label: label('هفته آینده', nextWeek),
      value: nextWeek,
    ),
  ];
}

/// Contextual reminder presets anchored to the subject's planned event time.
List<YadNegarDateTimePreset> buildYadNegarReminderDateTimePresets({
  required DateTime now,
  required DateTime? plannedAt,
  required bool plannedAtHasTime,
  bool includeAtPlannedTime = true,
}) {
  if (plannedAt == null || !plannedAtHasTime) {
    return const <YadNegarDateTimePreset>[];
  }

  const formatter = PersianDateTimeFormatter();
  final localNow = formatter.toDeviceLocal(now);
  final localPlannedAt = formatter.toDeviceLocal(plannedAt);
  final candidates = <YadNegarDateTimePreset>[
    if (includeAtPlannedTime)
      YadNegarDateTimePreset(
        id: 'at-planned-time',
        label: 'هم‌زمان با موعد',
        value: localPlannedAt,
      ),
    YadNegarDateTimePreset(
      id: 'before-15-minutes',
      label: '۱۵ دقیقه قبل',
      value: YadNegarTemporalEngine.reminderBeforeTopic(
        localPlannedAt,
        offset: const Duration(minutes: 15),
      ),
    ),
    YadNegarDateTimePreset(
      id: 'before-1-hour',
      label: '۱ ساعت قبل',
      value: YadNegarTemporalEngine.reminderBeforeTopic(
        localPlannedAt,
        offset: const Duration(hours: 1),
      ),
    ),
    YadNegarDateTimePreset(
      id: 'before-1-day',
      label: '۱ روز قبل',
      value: YadNegarTemporalEngine.reminderBeforeTopic(
        localPlannedAt,
        offset: const Duration(days: 1),
        calendarDay: true,
      ),
    ),
  ];

  return candidates
      .where((preset) => preset.value.isAfter(localNow))
      .toList(growable: false);
}

/// Date-only quick presets used by subject-detail rows.
/// Existing clock time and date-only intent are both preserved.
List<YadNegarDateTimePreset> buildYadNegarDatePresets({
  required DateTime now,
  required DateTime? current,
  required bool hasTime,
  int firstWeekday = DateTime.saturday,
  DateTime? relativeTo,
  bool relativeToHasTime = false,
}) {
  const formatter = PersianDateTimeFormatter();
  final localNow = formatter.toDeviceLocal(now);
  final source = formatter.toDeviceLocal(current ?? localNow);
  final localRelativeTo =
      relativeTo == null ? null : formatter.toDeviceLocal(relativeTo);
  DateTime atTime(DateTime date) => hasTime
      ? DateTime(date.year, date.month, date.day, source.hour, source.minute)
      : DateTime(date.year, date.month, date.day);
  final yesterday = YadNegarTemporalEngine.calendarDateOffset(localNow, -1);
  final today = DateTime(localNow.year, localNow.month, localNow.day);
  final tomorrow = YadNegarTemporalEngine.calendarDateOffset(localNow, 1);
  final dayAfterTomorrow =
      YadNegarTemporalEngine.calendarDateOffset(localNow, 2);
  final weekend = YadNegarTemporalEngine.weekEndDate(localNow, firstWeekday);
  final nextWeekStart =
      YadNegarTemporalEngine.nextWeekStartDate(localNow, firstWeekday);
  // Keep the established «هفته بعد» contract as exactly seven calendar days.
  final sevenDaysLater = YadNegarTemporalEngine.calendarDateOffset(localNow, 7);
  final presets = <YadNegarDateTimePreset>[];
  if (localRelativeTo != null && relativeToHasTime) {
    presets.addAll(
      buildYadNegarReminderDateTimePresets(
        now: localNow,
        plannedAt: localRelativeTo,
        plannedAtHasTime: true,
        includeAtPlannedTime: false,
      ),
    );
  }
  presets.addAll(<YadNegarDateTimePreset>[
    YadNegarDateTimePreset(
      id: 'yesterday',
      label: 'دیروز',
      value: atTime(yesterday),
      hasTime: hasTime,
    ),
    YadNegarDateTimePreset(
      id: 'today',
      label: 'امروز',
      value: atTime(today),
      hasTime: hasTime,
    ),
    YadNegarDateTimePreset(
      id: 'tomorrow',
      label: 'فردا',
      value: atTime(tomorrow),
      hasTime: hasTime,
    ),
    YadNegarDateTimePreset(
      id: 'day-after-tomorrow',
      label: 'پس‌فردا',
      value: atTime(dayAfterTomorrow),
      hasTime: hasTime,
    ),
    YadNegarDateTimePreset(
      id: 'weekend',
      label: 'آخر هفته',
      value: atTime(weekend),
      hasTime: hasTime,
    ),
    YadNegarDateTimePreset(
      id: 'next-week-start',
      label: 'هفته آینده',
      value: atTime(nextWeekStart),
      hasTime: hasTime,
    ),
    YadNegarDateTimePreset(
      id: 'next-week',
      label: 'هفته بعد',
      value: atTime(sevenDaysLater),
      hasTime: hasTime,
    ),
  ]);
  return presets;
}

/// Anchored floating menu shared by subject-detail date/time rows.
class YadNegarDateTimePresetMenu extends StatelessWidget {
  const YadNegarDateTimePresetMenu({
    super.key,
    required this.current,
    required this.currentHasTime,
    required this.onSelected,
    required this.onCustom,
    required this.child,
    this.clock = DateTime.now,
    this.itemKeyPrefix = 'yadnegar-date-time-shortcut',
    this.relativeTo,
    this.relativeToHasTime = false,
  });

  final DateTime? current;
  final bool currentHasTime;
  final ValueChanged<YadNegarDateTimePreset> onSelected;
  final VoidCallback onCustom;
  final Widget child;
  final DateTime Function() clock;
  final String itemKeyPrefix;
  final DateTime? relativeTo;
  final bool relativeToHasTime;

  bool _isSelected(
    DateTime? current,
    YadNegarDateTimePreset preset,
  ) {
    if (current == null ||
        current.year != preset.value.year ||
        current.month != preset.value.month ||
        current.day != preset.value.day ||
        currentHasTime != preset.hasTime) {
      return false;
    }
    return !preset.hasTime ||
        (current.hour == preset.value.hour &&
            current.minute == preset.value.minute);
  }

  @override
  Widget build(BuildContext context) {
    final presets = buildYadNegarDatePresets(
      now: clock(),
      current: current,
      hasTime: currentHasTime,
      firstWeekday: CalendarWeekStartScope.of(context),
      relativeTo: relativeTo,
      relativeToHasTime: relativeToHasTime,
    );
    return YadNegarFloatingMenuButton<String>(
      tooltip: 'انتخاب سریع تاریخ',
      padding: EdgeInsets.zero,
      child: child,
      itemBuilder: (context) => [
        for (final preset in presets)
          PopupMenuItem<String>(
            key: ValueKey('$itemKeyPrefix-${preset.id}'),
            value: preset.id,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    preset.label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (_isSelected(current, preset))
                  const Icon(Icons.check_rounded, size: 18),
              ],
            ),
          ),
        PopupMenuItem<String>(
          key: ValueKey('$itemKeyPrefix-custom'),
          value: 'custom',
          child: const Text('تاریخ و ساعت را انتخاب کنید'),
        ),
      ],
      onSelected: (id) {
        if (id == 'custom') {
          onCustom();
          return;
        }
        for (final preset in presets) {
          if (preset.id == id) {
            onSelected(preset);
            return;
          }
        }
      },
    );
  }
}

Future<DateTimeRange?> pickPersianTimelineDateRange(
  BuildContext context,
  DateTimeRange? initialRange, {
  int? firstWeekday,
}) {
  return showYadNegarPersianDateRangePicker(
    context: context,
    initialRange: initialRange,
    firstWeekday: firstWeekday,
  );
}

/// Shared typed selection entry point for every Timeline date/time field.
///
/// The result always distinguishes cancel, clear, date-only and date+time.
/// Date-only values are never inferred from midnight, and full date-time
/// selections are normalized to the minute precision offered by the clock.
/// Callers that already present contextual presets can set
/// [includeQuickPresets] to false so the custom action opens the calendar
/// directly instead of presenting a duplicate preset menu.
Future<PersianDateTimeSelection> pickPersianTimelineDateTimeSelection(
  BuildContext context,
  DateTime initialDateTime, {
  bool allowClear = true,
  bool allowDateOnly = true,
  bool includeQuickPresets = true,
  int? firstWeekday,
  DateTime Function() clock = DateTime.now,
}) async {
  const formatter = PersianDateTimeFormatter();
  final localInitialDateTime = formatter.toDeviceLocal(initialDateTime);
  if (includeQuickPresets) {
    final now = formatter.toDeviceLocal(clock());
    final weekStart = firstWeekday ?? CalendarWeekStartScope.of(context);
    final presets = buildYadNegarDateTimePresets(
      now: now,
      firstWeekday: weekStart,
      preserveTimeFrom: localInitialDateTime,
    );
    final screen = MediaQuery.sizeOf(context);
    final shortcut = await showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        screen.width * 0.18,
        screen.height * 0.28,
        screen.width * 0.18,
        screen.height * 0.28,
      ),
      items: [
        for (final preset in presets)
          PopupMenuItem<String>(
            key: ValueKey('timeline-date-time-shortcut-${preset.id}'),
            value: preset.id,
            child: ListTile(dense: true, title: Text(preset.label)),
          ),
        const PopupMenuItem<String>(
          key: ValueKey('timeline-date-time-shortcut-custom'),
          value: 'custom',
          child: ListTile(
            dense: true,
            leading: Icon(Icons.edit_calendar_outlined),
            title: Text('تاریخ و ساعت را انتخاب کنید'),
          ),
        ),
      ],
    );
    if (shortcut == null || !context.mounted) {
      return const PersianDateTimeCancelled();
    }
    if (shortcut != 'custom') {
      for (final preset in presets) {
        if (preset.id == shortcut) {
          return PersianDateTimeWithTimeSelection(preset.value);
        }
      }
      return const PersianDateTimeCancelled();
    }
  }
  if (!context.mounted) return const PersianDateTimeCancelled();
  var cleared = false;
  final date = await showYadNegarPersianDatePicker(
    context: context,
    initialDate: localInitialDateTime,
    onClear: allowClear ? () => cleared = true : null,
    firstWeekday: firstWeekday,
    clock: clock,
  );
  if (cleared) return const PersianDateTimeCleared();
  if (date == null || !context.mounted) {
    return const PersianDateTimeCancelled();
  }
  var selectedWithoutTime = false;
  final time = await showYadNegarPersianTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(localInitialDateTime),
    onWithoutTime: allowDateOnly ? () => selectedWithoutTime = true : null,
  );
  if (selectedWithoutTime) return PersianDateOnlySelection(date);
  if (time == null) return const PersianDateTimeCancelled();
  return PersianDateTimeWithTimeSelection(
    DateTime(date.year, date.month, date.day, time.hour, time.minute),
  );
}

/// Typed calendar-only selection for fields whose date and time are edited
/// independently. Clear and cancel are explicit outcomes; an existing clock
/// value is preserved only when the caller says that the field has a time.
Future<PersianDateTimeSelection> pickPersianTimelineDateSelection(
  BuildContext context,
  DateTime initialDateTime, {
  bool allowClear = true,
  bool preserveTime = false,
  PersianDateTimeFormatter formatter = const PersianDateTimeFormatter(),
  int? firstWeekday,
  DateTime Function() clock = DateTime.now,
}) async {
  if (!context.mounted) return const PersianDateTimeCancelled();
  final localInitialDateTime = formatter.toDeviceLocal(initialDateTime);
  var cleared = false;
  final selectedDate = await showYadNegarPersianDatePicker(
    context: context,
    initialDate: localInitialDateTime,
    formatter: formatter,
    onClear: allowClear ? () => cleared = true : null,
    firstWeekday: firstWeekday,
    clock: clock,
  );
  if (cleared) return const PersianDateTimeCleared();
  if (selectedDate == null || !context.mounted) {
    return const PersianDateTimeCancelled();
  }

  final date = DateTime(
    selectedDate.year,
    selectedDate.month,
    selectedDate.day,
  );
  if (!preserveTime) return PersianDateOnlySelection(date);
  return PersianDateTimeWithTimeSelection(
    DateTime(
      date.year,
      date.month,
      date.day,
      localInitialDateTime.hour,
      localInitialDateTime.minute,
    ),
  );
}

/// Shared typed time-field selection. When a date already exists, only the
/// clock is opened; otherwise the Jalali calendar is kept as an uncommitted
/// draft until the clock is confirmed. A clock cancellation never commits the
/// draft date, and choosing "without time" returns DateOnly explicitly.
Future<PersianDateTimeSelection> pickPersianTimelineTimeSelection(
  BuildContext context,
  DateTime? currentDateTime, {
  required DateTime fallbackDateTime,
  bool allowDateOnly = true,
  PersianDateTimeFormatter formatter = const PersianDateTimeFormatter(),
  DateTime Function() clock = DateTime.now,
}) async {
  if (!context.mounted) return const PersianDateTimeCancelled();
  final localFallbackDateTime = formatter.toDeviceLocal(fallbackDateTime);
  final localCurrentDateTime =
      currentDateTime == null ? null : formatter.toDeviceLocal(currentDateTime);

  late final DateTime date;
  if (localCurrentDateTime == null) {
    final selectedDate = await showYadNegarPersianDatePicker(
      context: context,
      initialDate: localFallbackDateTime,
      formatter: formatter,
      clock: clock,
    );
    if (selectedDate == null || !context.mounted) {
      return const PersianDateTimeCancelled();
    }
    date = DateTime(selectedDate.year, selectedDate.month, selectedDate.day);
  } else {
    date = localCurrentDateTime;
  }

  var selectedWithoutTime = false;
  final selectedTime = await showYadNegarPersianTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(date),
    formatter: formatter,
    onWithoutTime: allowDateOnly ? () => selectedWithoutTime = true : null,
  );
  if (!context.mounted) return const PersianDateTimeCancelled();
  if (selectedWithoutTime) return PersianDateOnlySelection(date);
  if (selectedTime == null) return const PersianDateTimeCancelled();

  return PersianDateTimeWithTimeSelection(
    DateTime(
      date.year,
      date.month,
      date.day,
      selectedTime.hour,
      selectedTime.minute,
    ),
  );
}

/// Typed reminder picker. Past initial values are clamped to now while
/// preserving the explicit cancellation, clear, date-only and date-time states.
Future<PersianDateTimeSelection> pickPersianFutureReminderDateTimeSelection(
  BuildContext context,
  DateTime initialDateTime, {
  int? firstWeekday,
  bool allowDateOnly = true,
  bool includeQuickPresets = true,
  DateTime Function() clock = DateTime.now,
}) {
  const formatter = PersianDateTimeFormatter();
  final now = formatter.toDeviceLocal(clock());
  final localInitialDateTime = formatter.toDeviceLocal(initialDateTime);
  final safeInitial =
      localInitialDateTime.isBefore(now) ? now : localInitialDateTime;
  return pickPersianTimelineDateTimeSelection(
    context,
    safeInitial,
    firstWeekday: firstWeekday,
    allowDateOnly: allowDateOnly,
    includeQuickPresets: includeQuickPresets,
    clock: clock,
  );
}

/// Backwards-compatible adapter. New application code should consume the
/// explicit [PersianDateTimeSelection] result above instead of side effects.
Future<DateTime?> pickPersianTimelineDateTime(
  BuildContext context,
  DateTime initialDateTime, {
  VoidCallback? onClear,
  ValueChanged<DateTime>? onDateOnly,
  int? firstWeekday,
  DateTime Function() clock = DateTime.now,
}) async {
  final result = await pickPersianTimelineDateTimeSelection(
    context,
    initialDateTime,
    allowClear: onClear != null,
    allowDateOnly: onDateOnly != null,
    firstWeekday: firstWeekday,
    clock: clock,
  );
  return switch (result) {
    PersianDateTimeCancelled() => null,
    PersianDateTimeCleared() => _clearAndReturnNull(onClear),
    PersianDateOnlySelection(:final value) =>
      _dateOnlyAndReturnNull(onDateOnly, value),
    PersianDateTimeWithTimeSelection(:final value) => value,
  };
}

DateTime? _clearAndReturnNull(VoidCallback? onClear) {
  onClear?.call();
  return null;
}

DateTime? _dateOnlyAndReturnNull(
  ValueChanged<DateTime>? onDateOnly,
  DateTime value,
) {
  onDateOnly?.call(value);
  return null;
}

Future<DateTime?> pickPersianFutureReminderDateTime(
  BuildContext context,
  DateTime initialDateTime, {
  VoidCallback? onClear,
  ValueChanged<DateTime>? onDateOnly,
  int? firstWeekday,
  DateTime Function() clock = DateTime.now,
}) async {
  const formatter = PersianDateTimeFormatter();
  final now = formatter.toDeviceLocal(clock());
  final localInitialDateTime = formatter.toDeviceLocal(initialDateTime);
  final safeInitial =
      localInitialDateTime.isBefore(now) ? now : localInitialDateTime;
  return pickPersianTimelineDateTime(
    context,
    safeInitial,
    onClear: onClear,
    onDateOnly: onDateOnly,
    firstWeekday: firstWeekday,
    clock: clock,
  );
}
