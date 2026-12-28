import 'package:timezone/timezone.dart' as tz;
import 'package:yadnegar/core/time/event_wall_clock_resolver.dart';

/// Timing relative to an event's own plan. This is independent from
/// whether the event's lifecycle state is completed, cancelled or skipped.
enum EventTimingStatus {
  unknown,
  early,
  onTime,
  late,
  unscheduled,
  pending,
  overdue,
}

class EventTimingPolicy {
  const EventTimingPolicy._();

  static EventTimingStatus classify({
    required DateTime? plannedAt,
    required bool plannedAtHasTime,
    required DateTime? actualAt,
    required bool actualAtHasTime,
    required DateTime now,
    String? timeZoneId,
  }) {
    if (timeZoneId == null) {
      return _classifyDeviceLocal(
        plannedAt: plannedAt,
        plannedAtHasTime: plannedAtHasTime,
        actualAt: actualAt,
        actualAtHasTime: actualAtHasTime,
        now: now,
      );
    }
    if (plannedAt == null) {
      return actualAt == null
          ? EventTimingStatus.unknown
          : EventTimingStatus.unscheduled;
    }

    try {
      final location = tz.getLocation(timeZoneId);
      if (actualAt == null) {
        final comparison = plannedAtHasTime
            ? _plannedInstant(plannedAt, location).compareTo(now.toUtc())
            : _compareCalendarDays(
                _calendarDay(plannedAt),
                _calendarDay(tz.TZDateTime.from(now.toUtc(), location)),
              );
        return comparison >= 0
            ? EventTimingStatus.pending
            : EventTimingStatus.overdue;
      }

      if (plannedAtHasTime && actualAtHasTime) {
        final comparison = actualAt.toUtc().compareTo(
              _plannedInstant(plannedAt, location),
            );
        if (comparison < 0) return EventTimingStatus.early;
        if (comparison > 0) return EventTimingStatus.late;
        return EventTimingStatus.onTime;
      }

      final plannedDay = _calendarDay(plannedAt);
      final actualLocal = actualAtHasTime
          ? tz.TZDateTime.from(actualAt.toUtc(), location)
          : actualAt;
      final dayComparison = _compareCalendarDays(
        _calendarDay(actualLocal),
        plannedDay,
      );
      if (plannedAtHasTime && !actualAtHasTime && dayComparison == 0) {
        return EventTimingStatus.unknown;
      }
      if (dayComparison < 0) return EventTimingStatus.early;
      if (dayComparison > 0) return EventTimingStatus.late;
      return EventTimingStatus.onTime;
    } catch (_) {
      // Invalid imported IANA identifiers must not crash the detail screen or
      // silently classify an event using the phone's unrelated time zone.
      return EventTimingStatus.unknown;
    }
  }

  static EventTimingStatus _classifyDeviceLocal({
    required DateTime? plannedAt,
    required bool plannedAtHasTime,
    required DateTime? actualAt,
    required bool actualAtHasTime,
    required DateTime now,
  }) {
    if (plannedAt == null) {
      return actualAt == null
          ? EventTimingStatus.unknown
          : EventTimingStatus.unscheduled;
    }
    if (actualAt == null) {
      final comparison = _compare(plannedAt, plannedAtHasTime, now, true);
      return comparison >= 0
          ? EventTimingStatus.pending
          : EventTimingStatus.overdue;
    }
    if (!actualAtHasTime && plannedAtHasTime) {
      final dayComparison = _compareDays(actualAt, plannedAt);
      if (dayComparison == 0) return EventTimingStatus.unknown;
      return dayComparison < 0
          ? EventTimingStatus.early
          : EventTimingStatus.late;
    }
    final comparison = _compare(
      actualAt,
      actualAtHasTime,
      plannedAt,
      plannedAtHasTime,
    );
    if (comparison < 0) return EventTimingStatus.early;
    if (comparison > 0) return EventTimingStatus.late;
    return EventTimingStatus.onTime;
  }

  static DateTime _plannedInstant(DateTime value, tz.Location location) {
    if (value.isUtc) return value.toUtc();
    return EventWallClockResolver.resolve(
      location,
      year: value.year,
      month: value.month,
      day: value.day,
      hour: value.hour,
      minute: value.minute,
      second: value.second,
      millisecond: value.millisecond,
      microsecond: value.microsecond,
    ).toUtc();
  }

  static DateTime _calendarDay(DateTime value) =>
      DateTime.utc(value.year, value.month, value.day);

  static int _compareCalendarDays(DateTime left, DateTime right) =>
      _calendarDay(left).compareTo(_calendarDay(right));

  static int _compareDays(DateTime left, DateTime right) {
    final leftDay = DateTime(left.year, left.month, left.day);
    final rightDay = DateTime(right.year, right.month, right.day);
    return leftDay.compareTo(rightDay);
  }

  /// If either side is date-only, compare at shared calendar-day precision.
  /// Never manufacture midnight as an event time.
  static int _compare(
    DateTime left,
    bool leftHasTime,
    DateTime right,
    bool rightHasTime,
  ) {
    if (!leftHasTime || !rightHasTime) {
      return _compareDays(left, right);
    }
    return left.compareTo(right);
  }
}
