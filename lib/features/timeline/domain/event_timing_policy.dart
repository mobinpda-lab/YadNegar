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
    final zoneId = timeZoneId?.trim();
    if (zoneId != null && zoneId.isNotEmpty) {
      try {
        return _classifyInEventZone(
          plannedAt: plannedAt,
          plannedAtHasTime: plannedAtHasTime,
          actualAt: actualAt,
          actualAtHasTime: actualAtHasTime,
          now: now,
          location: tz.getLocation(zoneId),
        );
      } on Object {
        // A corrupt/unknown persisted zone must not crash the detail screen or
        // silently fall back to a different device zone.
        return EventTimingStatus.unknown;
      }
    }

    // Legacy records without an event zone retain their established
    // device-local comparison semantics.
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

  static EventTimingStatus _classifyInEventZone({
    required DateTime? plannedAt,
    required bool plannedAtHasTime,
    required DateTime? actualAt,
    required bool actualAtHasTime,
    required DateTime now,
    required tz.Location location,
  }) {
    if (plannedAt == null) {
      return actualAt == null
          ? EventTimingStatus.unknown
          : EventTimingStatus.unscheduled;
    }
    if (actualAt == null) {
      final comparison = plannedAtHasTime
          ? _plannedInstant(plannedAt, location).compareTo(now.toUtc())
          : _calendarDay(plannedAt).compareTo(_eventCalendarDay(now, location));
      return comparison >= 0
          ? EventTimingStatus.pending
          : EventTimingStatus.overdue;
    }

    if (!actualAtHasTime && plannedAtHasTime) {
      final dayComparison = _eventCalendarDay(actualAt, location)
          .compareTo(_calendarDay(plannedAt));
      if (dayComparison == 0) return EventTimingStatus.unknown;
      return dayComparison < 0
          ? EventTimingStatus.early
          : EventTimingStatus.late;
    }

    if (!actualAtHasTime || !plannedAtHasTime) {
      final actualDay = _eventCalendarDay(actualAt, location);
      final comparison = actualDay.compareTo(_calendarDay(plannedAt));
      if (comparison < 0) return EventTimingStatus.early;
      if (comparison > 0) return EventTimingStatus.late;
      return EventTimingStatus.onTime;
    }

    final comparison =
        actualAt.toUtc().compareTo(_plannedInstant(plannedAt, location));
    if (comparison < 0) return EventTimingStatus.early;
    if (comparison > 0) return EventTimingStatus.late;
    return EventTimingStatus.onTime;
  }

  /// Planned values are wall-clock components in the event's IANA zone;
  /// actual/now values are instants and are converted into that same zone.
  static DateTime _plannedInstant(DateTime plannedAt, tz.Location location) =>
      EventWallClockResolver.resolve(
        location,
        year: plannedAt.year,
        month: plannedAt.month,
        day: plannedAt.day,
        hour: plannedAt.hour,
        minute: plannedAt.minute,
        second: plannedAt.second,
        millisecond: plannedAt.millisecond,
        microsecond: plannedAt.microsecond,
      ).toUtc();

  static DateTime _eventCalendarDay(DateTime instant, tz.Location location) {
    final local = tz.TZDateTime.from(instant.toUtc(), location);
    return _calendarDay(local);
  }

  static DateTime _calendarDay(DateTime value) =>
      DateTime.utc(value.year, value.month, value.day);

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

  static int _compareDays(DateTime left, DateTime right) =>
      _calendarDay(left).compareTo(_calendarDay(right));
}
