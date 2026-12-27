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
