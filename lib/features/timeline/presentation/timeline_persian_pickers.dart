import 'package:flutter/material.dart';
import 'package:yadnegar/core/presentation/persian_date_picker.dart';
import 'package:yadnegar/core/presentation/persian_date_range_picker.dart';
import 'package:yadnegar/core/presentation/persian_time_picker.dart';

Future<DateTimeRange?> pickPersianTimelineDateRange(
  BuildContext context,
  DateTimeRange? initialRange, {
  int firstWeekday = DateTime.saturday,
}) {
  return showYadNegarPersianDateRangePicker(
    context: context,
    initialRange: initialRange,
    firstWeekday: firstWeekday,
  );
}

Future<DateTime?> pickPersianTimelineDateTime(
  BuildContext context,
  DateTime initialDateTime, {
  VoidCallback? onClear,
  ValueChanged<DateTime>? onDateOnly,
  int firstWeekday = DateTime.saturday,
}) async {
  final date = await showYadNegarPersianDatePicker(
    context: context,
    initialDate: initialDateTime,
    onClear: onClear,
    firstWeekday: firstWeekday,
  );
  if (date == null || !context.mounted) {
    return null;
  }

  var selectedWithoutTime = false;
  final time = await showYadNegarPersianTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(initialDateTime),
    onWithoutTime: onDateOnly == null
        ? null
        : () => selectedWithoutTime = true,
  );
  if (selectedWithoutTime) {
    onDateOnly?.call(DateTime(date.year, date.month, date.day));
    return null;
  }
  if (time == null) {
    return null;
  }

  // The picker exposes minute precision only. Carrying hidden seconds or
  // fractional seconds from the old value would persist a time the user did
  // not select and could shift reminders or timeline ordering.
  return DateTime(
    date.year,
    date.month,
    date.day,
    time.hour,
    time.minute,
  );
}

Future<DateTime?> pickPersianFutureReminderDateTime(
  BuildContext context,
  DateTime initialDateTime, {
  VoidCallback? onClear,
  ValueChanged<DateTime>? onDateOnly,
  int firstWeekday = DateTime.saturday,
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
