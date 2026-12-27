/// Pure calendar and wall-clock calculations for YadNegar's date/time flows.
///
/// This layer intentionally contains no widgets, persistence, or formatting.
abstract final class YadNegarTemporalEngine {
  static DateTime todayLater(DateTime now) {
    final candidate = now.add(const Duration(hours: 12));
    if (!_sameDate(candidate, now)) {
      return DateTime(now.year, now.month, now.day + 1, 7);
    }
    return DateTime(
      candidate.year,
      candidate.month,
      candidate.day,
      candidate.hour,
      candidate.minute,
    );
  }

  static DateTime oneHourLater(DateTime now) {
    final value = now.add(const Duration(hours: 1));
    return DateTime(
      value.year,
      value.month,
      value.day,
      value.hour,
      value.minute,
    );
  }

  /// Adds one local calendar day while retaining the phone's wall-clock time.
  static DateTime oneDayLater(DateTime now) => DateTime(
        now.year,
        now.month,
        now.day + 1,
        now.hour,
        now.minute,
      );

  static DateTime tomorrowAt(DateTime now, DateTime timeSource) => DateTime(
        now.year,
        now.month,
        now.day + 1,
        timeSource.hour,
        timeSource.minute,
      );

  static DateTime calendarDateOffset(DateTime now, int days) =>
      DateTime(now.year, now.month, now.day + days);

  /// Signed difference between two local calendar dates, independent of DST.
  ///
  /// Comparing local midnights with [Duration.inDays] is incorrect on a
  /// 23-hour or 25-hour daylight-saving transition. Extracting the calendar
  /// components and comparing UTC ordinals preserves calendar-day semantics.
  static int calendarDayDifference(DateTime from, DateTime to) =>
      DateTime.utc(to.year, to.month, to.day)
          .difference(DateTime.utc(from.year, from.month, from.day))
          .inDays;

  /// Returns the next occurrence of the configured week-start day.
  /// If today is already that day, the next occurrence is seven days away.

  /// Last day of the current configured calendar week (not a fixed weekday).
  static DateTime weekEndDate(DateTime now, int firstWeekday) {
    if (firstWeekday < DateTime.monday || firstWeekday > DateTime.sunday) {
      throw ArgumentError.value(firstWeekday, 'firstWeekday');
    }
    final lastWeekday = (firstWeekday + 5) % DateTime.daysPerWeek + 1;
    final daysUntilEnd = (lastWeekday - now.weekday + DateTime.daysPerWeek) %
        DateTime.daysPerWeek;
    return calendarDateOffset(now, daysUntilEnd);
  }

  static DateTime nextWeekStartDate(DateTime now, int firstWeekday) {
    if (firstWeekday < DateTime.monday || firstWeekday > DateTime.sunday) {
      throw ArgumentError.value(firstWeekday, 'firstWeekday');
    }
    final difference = (firstWeekday - now.weekday + DateTime.daysPerWeek) %
        DateTime.daysPerWeek;
    final days = difference == 0 ? DateTime.daysPerWeek : difference;
    return DateTime(now.year, now.month, now.day + days);
  }

  static DateTime reminderBeforeTopic(
    DateTime topicDateTime, {
    required Duration offset,
    bool calendarDay = false,
  }) {
    final value = calendarDay
        ? DateTime(
            topicDateTime.year,
            topicDateTime.month,
            topicDateTime.day - 1,
            topicDateTime.hour,
            topicDateTime.minute,
          )
        : topicDateTime.subtract(offset);
    return DateTime(
      value.year,
      value.month,
      value.day,
      value.hour,
      value.minute,
    );
  }

  static DateTime nextWeekAt(
    DateTime now,
    int firstWeekday,
    DateTime timeSource,
  ) {
    final date = nextWeekStartDate(now, firstWeekday);
    return DateTime(
      date.year,
      date.month,
      date.day,
      timeSource.hour,
      timeSource.minute,
    );
  }

  static bool _sameDate(DateTime left, DateTime right) =>
      left.year == right.year &&
      left.month == right.month &&
      left.day == right.day;
}
