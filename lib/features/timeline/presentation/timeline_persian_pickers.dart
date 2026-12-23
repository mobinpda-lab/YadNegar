import 'package:flutter/material.dart';
import 'package:yadnegar/core/presentation/persian_date_picker.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';
import 'package:yadnegar/core/presentation/persian_date_range_picker.dart';
import 'package:yadnegar/core/presentation/persian_time_picker.dart';

Future<DateTimeRange?> pickPersianTimelineDateRange(
  BuildContext context,
  DateTimeRange? initialRange,
) {
  return showYadNegarPersianDateRangePicker(
    context: context,
    initialRange: initialRange,
  );
}

DateTime? resolvePersianLocalDateAndTime(
  BuildContext context,
  DateTime date,
  TimeOfDay time,
) {
  final resolution = const PersianDateTimeFormatter().resolveLocalDateAndTime(
    date,
    hour: time.hour,
    minute: time.minute,
  );
  if (resolution.isValid) return resolution.value;

  final message = switch (resolution.status) {
    LocalDateTimeStatus.nonexistent =>
      'این ساعت در منطقه زمانی دستگاه وجود ندارد؛ ساعت دیگری انتخاب کنید.',
    LocalDateTimeStatus.ambiguous =>
      'این ساعت به دلیل تغییر ساعت رسمی دو بار رخ می‌دهد؛ ساعت دیگری انتخاب کنید.',
    LocalDateTimeStatus.valid => '',
  };
  ScaffoldMessenger.maybeOf(context)?.showSnackBar(
    SnackBar(content: Text(message)),
  );
  return null;
}

Future<DateTime?> pickPersianTimelineDateTime(
  BuildContext context,
  DateTime initialDateTime, {
  VoidCallback? onClear,
  ValueChanged<DateTime>? onDateOnly,
}) async {
  final date = await showYadNegarPersianDatePicker(
    context: context,
    initialDate: initialDateTime,
    onClear: onClear,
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
  return resolvePersianLocalDateAndTime(context, date, time);
}

Future<DateTime?> pickPersianFutureReminderDateTime(
  BuildContext context,
  DateTime initialDateTime, {
  VoidCallback? onClear,
  ValueChanged<DateTime>? onDateOnly,
}) async {
  final now = DateTime.now();
  final safeInitial = initialDateTime.isBefore(now) ? now : initialDateTime;
  return pickPersianTimelineDateTime(
    context,
    safeInitial,
    onClear: onClear,
    onDateOnly: onDateOnly,
  );
}
