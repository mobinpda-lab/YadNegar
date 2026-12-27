/// Explicit result contract for every shared Persian date/time selection flow.
///
/// Cancellation, clearing, a calendar date without a clock time, and a full
/// date-time are intentionally distinct outcomes. This prevents a cancelled
/// dialog from being interpreted as a request to delete a stored value.
sealed class PersianDateTimeSelection {
  const PersianDateTimeSelection();
}

DateTime _deviceLocal(DateTime value) => value.isUtc ? value.toLocal() : value;

/// The user dismissed a picker without changing the existing value.
final class PersianDateTimeCancelled extends PersianDateTimeSelection {
  const PersianDateTimeCancelled();
}

/// The user explicitly requested removal of the optional date/time value.
final class PersianDateTimeCleared extends PersianDateTimeSelection {
  const PersianDateTimeCleared();
}

/// A Jalali calendar date selected without a clock time.
///
/// The value is normalized to local calendar midnight only as a date carrier;
/// callers must persist/display it with their existing hasTime=false flag.
final class PersianDateOnlySelection extends PersianDateTimeSelection {
  PersianDateOnlySelection(DateTime date)
      : value = _dateOnly(_deviceLocal(date));

  final DateTime value;
}

/// A selected local date and 24-hour time at minute precision.
DateTime _dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

DateTime _dateTimeToMinute(DateTime value) => DateTime(
      value.year,
      value.month,
      value.day,
      value.hour,
      value.minute,
    );

final class PersianDateTimeWithTimeSelection extends PersianDateTimeSelection {
  PersianDateTimeWithTimeSelection(DateTime value)
      : value = _dateTimeToMinute(_deviceLocal(value));

  final DateTime value;
}
Formatted 1 file (1 changed) in 0.17 seconds.
