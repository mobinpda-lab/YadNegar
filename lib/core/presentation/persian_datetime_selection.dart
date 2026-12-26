/// Explicit result contract for every shared Persian date/time selection flow.
///
/// Cancellation, clearing, a calendar date without a clock time, and a full
/// date-time are intentionally distinct outcomes. This prevents a cancelled
/// dialog from being interpreted as a request to delete a stored value.
sealed class PersianDateTimeSelection {
  const PersianDateTimeSelection();
}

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
      : value = DateTime(date.year, date.month, date.day);

  final DateTime value;
}

/// A selected local date and 24-hour time at minute precision.
final class PersianDateTimeWithTimeSelection
    extends PersianDateTimeSelection {
  PersianDateTimeWithTimeSelection(DateTime value)
      : value = DateTime(
          value.year,
          value.month,
          value.day,
          value.hour,
          value.minute,
        );

  final DateTime value;
}
