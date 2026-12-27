/// Pure calendar and wall-clock calculations for YadNegar's date/time flows.
///
/// This layer intentionally contains no widgets, persistence, or formatting.
abstract final class YadNegarTemporalEngine {
  static DateTime _deviceLocal(DateTime value) =>
      value.isUtc ? value.toLocal() : value;

  static DateTime _minutePrecision(DateTime value) {
    final truncatedMilliseconds = value.millisecondsSinceEpoch -
        value.second * Duration.millisecondsPerSecond -
        value.millisecond;
    return DateTime.fromMillisecondsSinceEpoch(truncatedMilliseconds);
  }

  static DateTime todayLater(DateTime now) {
    final localNow = _deviceLocal(now);
    final candidate = localNow.add(const Duration(hours: 12));
    if (!_sameDate(candidate, localNow)) {
      return DateTime(localNow.year, localNow.month, localNow.day + 1, 7);
    }
    return _minutePrecision(candidate);
  }

  static DateTime oneHourLater(DateTime now) {
    final localNow = _deviceLocal(now);
    return _minutePrecision(localNow.add(const Duration(hours: 1)));
  }

  /// Adds one local calendar day while retaining the phone's wall-clock time.
  static DateTime oneDayLater(DateTime now) {
    final localNow = _deviceLocal(now);
    return DateTime(
      localNow.year,
      localNow.month,
      localNow.day + 1,
      localNow.hour,
      localNow.minute,
    );
  }

  static DateTime tomorrowAt(DateTime now, DateTime timeSource) {
    final localNow = _deviceLocal(now);
    final localTimeSource = _deviceLocal(timeSource);
    return DateTime(
      localNow.year,
      localNow.month,
      localNow.day + 1,
      localTimeSource.hour,
      localTimeSource.minute,
    );
  }

  static DateTime calendarDateOffset(DateTime now, int days) {
    final localNow = _deviceLocal(now);
    return DateTime(localNow.year, localNow.month, localNow.day + days);
  }

  /// Signed difference between two local calendar dates, independent of DST.
  ///
  /// Comparing local midnights with [Duration.inDays] is incorrect on a
  /// 23-hour or 25-hour daylight-saving transition. Extracting the calendar
  /// components and comparing UTC ordinals preserves calendar-day semantics.
  static int calendarDayDifference(DateTime from, DateTime to) {
    final localFrom = _deviceLocal(from);
    final localTo = _deviceLocal(to);
    return DateTime.utc(localTo.year, localTo.month, localTo.day)
        .difference(
            DateTime.utc(localFrom.year, localFrom.month, localFrom.day))
        .inDays;
  }

  /// Returns the next occurrence of the configured week-start day.
  /// If today is already that day, the next occurrence is seven days away.

  /// Last day of the current configured calendar week (not a fixed weekday).
  static DateTime weekEndDate(DateTime now, int firstWeekday) {
    if (firstWeekday < DateTime.monday || firstWeekday > DateTime.sunday) {
      throw ArgumentError.value(firstWeekday, 'firstWeekday');
    }
    final localNow = _deviceLocal(now);
    final lastWeekday = (firstWeekday + 5) % DateTime.daysPerWeek + 1;
    final daysUntilEnd =
        (lastWeekday - localNow.weekday + DateTime.daysPerWeek) %
            DateTime.daysPerWeek;
    return calendarDateOffset(localNow, daysUntilEnd);
  }

  static DateTime nextWeekStartDate(DateTime now, int firstWeekday) {
    if (firstWeekday < DateTime.monday || firstWeekday > DateTime.sunday) {
      throw ArgumentError.value(firstWeekday, 'firstWeekday');
    }
    final localNow = _deviceLocal(now);
    final difference =
        (firstWeekday - localNow.weekday + DateTime.daysPerWeek) %
            DateTime.daysPerWeek;
    final days = difference == 0 ? DateTime.daysPerWeek : difference;
    return DateTime(localNow.year, localNow.month, localNow.day + days);
  }

  static DateTime reminderBeforeTopic(
    DateTime topicDateTime, {
    required Duration offset,
    bool calendarDay = false,
  }) {
    final localTopicDateTime = _deviceLocal(topicDateTime);
    if (calendarDay) {
      return DateTime(
        localTopicDateTime.year,
        localTopicDateTime.month,
        localTopicDateTime.day - 1,
        localTopicDateTime.hour,
        localTopicDateTime.minute,
      );
    }
    return _minutePrecision(localTopicDateTime.subtract(offset));
  }

  static DateTime nextWeekAt(
    DateTime now,
    int firstWeekday,
    DateTime timeSource,
  ) {
    final date = nextWeekStartDate(now, firstWeekday);
    final localTimeSource = _deviceLocal(timeSource);
    return DateTime(
      date.year,
      date.month,
      date.day,
      localTimeSource.hour,
      localTimeSource.minute,
    );
  }

  static bool _sameDate(DateTime left, DateTime right) =>
      left.year == right.year &&
      left.month == right.month &&
      left.day == right.day;
}
Formatted 1 file (1 changed) in 0.20 seconds.
