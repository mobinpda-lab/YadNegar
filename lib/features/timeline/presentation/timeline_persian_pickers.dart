import 'package:flutter/material.dart';
import 'package:yadnegar/core/presentation/calendar_week_start_scope.dart';
import 'package:yadnegar/core/presentation/yadnegar_floating_menu_button.dart';
import 'package:yadnegar/core/presentation/persian_date_picker.dart';
import 'package:yadnegar/core/presentation/persian_date_range_picker.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';
import 'package:yadnegar/core/presentation/persian_datetime_selection.dart';
import 'package:yadnegar/core/presentation/persian_time_picker.dart';

String _persianWeekdayName(int weekday) => switch (weekday) {
      DateTime.saturday => 'شنبه',
      DateTime.sunday => 'یکشنبه',
      DateTime.monday => 'دوشنبه',
      DateTime.tuesday => 'سه‌شنبه',
      DateTime.wednesday => 'چهارشنبه',
      DateTime.thursday => 'پنجشنبه',
      DateTime.friday => 'جمعه',
      _ => '',
    };

class YadNegarDateTimePreset {
  const YadNegarDateTimePreset({
    required this.id,
    required this.label,
    required this.value,
  });

  final String id;
  final String label;
  final DateTime value;
}

/// Single source for the three date/time quick presets across the application.
List<YadNegarDateTimePreset> buildYadNegarDateTimePresets({
  required DateTime now,
  required int firstWeekday,
}) {
  final today = DateTime(now.year, now.month, now.day);
  final tomorrow = today.add(const Duration(days: 1));
  final daysUntilStart = (firstWeekday - now.weekday + DateTime.daysPerWeek) %
      DateTime.daysPerWeek;
  final daysToNextWeek = daysUntilStart == 0 ? 7 : daysUntilStart;
  final nextWeek = today.add(Duration(days: daysToNextWeek));
  final presets = <YadNegarDateTimePreset>[];
  final todayLater = DateTime(today.year, today.month, today.day, 17);
  if (todayLater.isAfter(now)) {
    presets.add(
      YadNegarDateTimePreset(
        id: 'today-later',
        label: 'امروز بعداً (${_persianWeekdayName(today.weekday)}، ۱۷:۰۰)',
        value: todayLater,
      ),
    );
  }
  presets
    ..add(
      YadNegarDateTimePreset(
        id: 'tomorrow',
        label: 'فردا (${_persianWeekdayName(tomorrow.weekday)}، ۰۹:۰۰)',
        value: DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 9),
      ),
    )
    ..add(
      YadNegarDateTimePreset(
        id: 'next-week',
        label: 'هفته آینده (${_persianWeekdayName(nextWeek.weekday)}، ۰۹:۰۰)',
        value: DateTime(nextWeek.year, nextWeek.month, nextWeek.day, 9),
      ),
    );
  return presets;
}

/// Date-only quick presets used by subject-detail rows.
///
/// They preserve an existing clock time and preserve date-only intent. The
/// "هفته بعد" preset remains exactly seven calendar days after today; the
/// configured week-start setting only affects calendar layout, not this action.
List<YadNegarDateTimePreset> buildYadNegarDatePresets({
  required DateTime now,
  required DateTime? current,
  required bool hasTime,
}) {
  final source = current ?? now;
  DateTime value(int daysFromToday) => DateTime(
        now.year,
        now.month,
        now.day + daysFromToday,
        hasTime ? source.hour : 0,
        hasTime ? source.minute : 0,
        hasTime ? source.second : 0,
        hasTime ? source.millisecond : 0,
        hasTime ? source.microsecond : 0,
      );
  return [
    YadNegarDateTimePreset(id: 'today', label: 'امروز', value: value(0)),
    YadNegarDateTimePreset(id: 'tomorrow', label: 'فردا', value: value(1)),
    YadNegarDateTimePreset(id: 'next-week', label: 'هفته بعد', value: value(7)),
  ];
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
  });

  final DateTime? current;
  final bool currentHasTime;
  final ValueChanged<DateTime> onSelected;
  final VoidCallback onCustom;
  final Widget child;
  final DateTime Function() clock;
  final String itemKeyPrefix;

  bool _isSelected(DateTime? current, DateTime value) =>
      current != null &&
      current.year == value.year &&
      current.month == value.month &&
      current.day == value.day;

  @override
  Widget build(BuildContext context) {
    final presets = buildYadNegarDatePresets(
      now: clock(),
      current: current,
      hasTime: currentHasTime,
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
                if (_isSelected(current, preset.value))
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
            onSelected(preset.value);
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
}) async {
  if (includeQuickPresets) {
    final now = DateTime.now();
    final weekStart = firstWeekday ?? CalendarWeekStartScope.of(context);
    final presets = buildYadNegarDateTimePresets(
      now: now,
      firstWeekday: weekStart,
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
    initialDate: initialDateTime,
    onClear: allowClear ? () => cleared = true : null,
    firstWeekday: firstWeekday,
  );
  if (cleared) return const PersianDateTimeCleared();
  if (date == null || !context.mounted) {
    return const PersianDateTimeCancelled();
  }
  var selectedWithoutTime = false;
  final time = await showYadNegarPersianTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(initialDateTime),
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
}) async {
  if (!context.mounted) return const PersianDateTimeCancelled();
  var cleared = false;
  final selectedDate = await showYadNegarPersianDatePicker(
    context: context,
    initialDate: initialDateTime,
    formatter: formatter,
    onClear: allowClear ? () => cleared = true : null,
    firstWeekday: firstWeekday,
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
      initialDateTime.hour,
      initialDateTime.minute,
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
}) async {
  if (!context.mounted) return const PersianDateTimeCancelled();

  late final DateTime date;
  if (currentDateTime == null) {
    final selectedDate = await showYadNegarPersianDatePicker(
      context: context,
      initialDate: fallbackDateTime,
      formatter: formatter,
    );
    if (selectedDate == null || !context.mounted) {
      return const PersianDateTimeCancelled();
    }
    date = DateTime(selectedDate.year, selectedDate.month, selectedDate.day);
  } else {
    date = currentDateTime;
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
}) {
  final now = DateTime.now();
  final safeInitial = initialDateTime.isBefore(now) ? now : initialDateTime;
  return pickPersianTimelineDateTimeSelection(
    context,
    safeInitial,
    firstWeekday: firstWeekday,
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
}) async {
  final result = await pickPersianTimelineDateTimeSelection(
    context,
    initialDateTime,
    allowClear: onClear != null,
    allowDateOnly: onDateOnly != null,
    firstWeekday: firstWeekday,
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
}) async {
  final now = DateTime.now();
  final safeInitial = initialDateTime.isBefore(now) ? now : initialDateTime;
  return pickPersianTimelineDateTime(
    context,
    safeInitial,
    onClear: onClear,
    onDateOnly: onDateOnly,
    firstWeekday: firstWeekday,
  );
}
