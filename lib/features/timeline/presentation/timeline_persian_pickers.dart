import 'package:flutter/material.dart';
import 'package:yadnegar/core/presentation/calendar_week_start_scope.dart';
import 'package:yadnegar/core/presentation/persian_date_picker.dart';
import 'package:yadnegar/core/presentation/persian_date_range_picker.dart';
import 'package:yadnegar/core/presentation/persian_datetime_selection.dart';
import 'package:yadnegar/core/presentation/persian_time_picker.dart';

enum _TimelineDateTimeShortcut {
  todayLater,
  tomorrow,
  nextWeek,
  custom,
}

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
Future<PersianDateTimeSelection> pickPersianTimelineDateTimeSelection(
  BuildContext context,
  DateTime initialDateTime, {
  bool allowClear = true,
  bool allowDateOnly = true,
  int? firstWeekday,
}) async {
  final now = DateTime.now();
  final tomorrow = DateTime(now.year, now.month, now.day + 1);
  final weekStart = firstWeekday ?? CalendarWeekStartScope.of(context);
  final daysUntilStart =
      (weekStart - now.weekday + DateTime.daysPerWeek) % DateTime.daysPerWeek;
  final daysToNextWeek = daysUntilStart == 0 ? 7 : daysUntilStart;
  final nextWeek = DateTime(now.year, now.month, now.day + daysToNextWeek);
  final screen = MediaQuery.sizeOf(context);
  final shortcut = await showMenu<_TimelineDateTimeShortcut>(
    context: context,
    position: RelativeRect.fromLTRB(
      screen.width * 0.18,
      screen.height * 0.28,
      screen.width * 0.18,
      screen.height * 0.28,
    ),
    items: [
      PopupMenuItem(
        key: const ValueKey('timeline-date-time-shortcut-today-later'),
        value: _TimelineDateTimeShortcut.todayLater,
        child: ListTile(
          dense: true,
          leading: const Icon(Icons.history_rounded),
          title: Text(
            'امروز بعداً (${_persianWeekdayName(now.weekday)}، ۱۷:۰۰)',
          ),
        ),
      ),
      PopupMenuItem(
        key: const ValueKey('timeline-date-time-shortcut-tomorrow'),
        value: _TimelineDateTimeShortcut.tomorrow,
        child: ListTile(
          dense: true,
          leading: const Icon(Icons.access_time_rounded),
          title: Text('فردا (${_persianWeekdayName(tomorrow.weekday)} ۰۹:۰۰)'),
        ),
      ),
      PopupMenuItem(
        key: const ValueKey('timeline-date-time-shortcut-next-week'),
        value: _TimelineDateTimeShortcut.nextWeek,
        child: ListTile(
          dense: true,
          leading: const Icon(Icons.update_rounded),
          title: Text(
            'هفته آینده (${_persianWeekdayName(nextWeek.weekday)} ۰۹:۰۰)',
          ),
        ),
      ),
      const PopupMenuItem(
        key: ValueKey('timeline-date-time-shortcut-custom'),
        value: _TimelineDateTimeShortcut.custom,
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

  switch (shortcut) {
    case _TimelineDateTimeShortcut.todayLater:
      return PersianDateTimeWithTimeSelection(
        DateTime(now.year, now.month, now.day, 17),
      );
    case _TimelineDateTimeShortcut.tomorrow:
      return PersianDateTimeWithTimeSelection(
        DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 9),
      );
    case _TimelineDateTimeShortcut.nextWeek:
      return PersianDateTimeWithTimeSelection(
        DateTime(nextWeek.year, nextWeek.month, nextWeek.day, 9),
      );
    case _TimelineDateTimeShortcut.custom:
      break;
  }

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
  if (selectedWithoutTime) {
    return PersianDateOnlySelection(date);
  }
  if (time == null) return const PersianDateTimeCancelled();

  return PersianDateTimeWithTimeSelection(
    DateTime(date.year, date.month, date.day, time.hour, time.minute),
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
