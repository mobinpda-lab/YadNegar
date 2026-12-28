import 'package:timezone/timezone.dart' as tz;

/// Resolves a local wall-clock value in an IANA zone without relying on the
/// timezone package's implicit handling of DST gaps and overlaps.
///
/// Policy:
/// - A nonexistent spring-forward time moves forward by the DST gap while
///   preserving its minute/second position (02:30 -> 03:30).
/// - An ambiguous fall-back time chooses the earlier daylight-time occurrence,
///   matching Android's `ZonedDateTime.of(LocalDateTime, ZoneId)` behavior.
/// - Ordinary wall-clock values retain their exact components.
abstract final class EventWallClockResolver {
  static tz.TZDateTime resolve(
    tz.Location location, {
    required int year,
    required int month,
    required int day,
    required int hour,
    required int minute,
    int second = 0,
    int millisecond = 0,
    int microsecond = 0,
  }) {
    final wallClock = DateTime.utc(
      year,
      month,
      day,
      hour,
      minute,
      second,
      millisecond,
      microsecond,
    );

    // Four probes capture the offsets before and after a nearby transition.
    const probes = <Duration>[
      Duration(hours: -36),
      Duration(hours: -12),
      Duration(hours: 12),
      Duration(hours: 36),
    ];
    final offsets = <Duration>{
      for (final probe in probes)
        tz.TZDateTime.from(wallClock.add(probe), location).timeZoneOffset,
    };

    final exact = <tz.TZDateTime>[];
    final forward = <({Duration delta, tz.TZDateTime value})>[];
    for (final offset in offsets) {
      final instant = wallClock.subtract(offset);
      final local = tz.TZDateTime.from(instant, location);
      if (_matches(
        local,
        year: year,
        month: month,
        day: day,
        hour: hour,
        minute: minute,
        second: second,
        millisecond: millisecond,
        microsecond: microsecond,
      )) {
        exact.add(local);
        continue;
      }

      final resolvedWallClock = DateTime.utc(
        local.year,
        local.month,
        local.day,
        local.hour,
        local.minute,
        local.second,
        local.millisecond,
        local.microsecond,
      );
      final delta = resolvedWallClock.difference(wallClock);
      if (!delta.isNegative && delta <= const Duration(hours: 26)) {
        forward.add((delta: delta, value: local));
      }
    }

    if (exact.isNotEmpty) {
      // During fall-back, choose the first occurrence (daylight time), matching
      // the Android notification plugin's native wall-clock resolution.
      exact.sort(
        (left, right) =>
            left.millisecondsSinceEpoch.compareTo(right.millisecondsSinceEpoch),
      );
      return exact.first;
    }

    if (forward.isNotEmpty) {
      forward.sort((left, right) => left.delta.compareTo(right.delta));
      return forward.first.value;
    }

    throw StateError(
      'Unable to resolve wall-clock time in IANA zone: ${location.name}',
    );
  }

  /// Resolves the next configured daily wall-clock slot in the event's
  /// persisted IANA timezone, independent of the device's current timezone.
  /// The returned DateTime is a wall-clock carrier; [timeZoneId] remains the
  /// authority used by persistence and the reminder scheduler.
  static DateTime nextDailyOccurrence({
    required DateTime referenceAt,
    DateTime? calendarAnchorAt,
    required String timeZoneId,
    required Iterable<int> minuteOfDay,
  }) {
    final minutes = minuteOfDay.toList()..sort();
    if (minutes.isEmpty) {
      throw ArgumentError.value(
          minuteOfDay, 'minuteOfDay', 'Must not be empty.');
    }
    for (final minute in minutes) {
      if (minute < 0 || minute >= 24 * 60) {
        throw RangeError.range(minute, 0, 1439, 'minuteOfDay');
      }
    }

    final location = tz.getLocation(timeZoneId);
    final referenceInstant = referenceAt.toUtc();
    final calendarInstant = (calendarAnchorAt ?? referenceAt).toUtc();
    final calendarDate = tz.TZDateTime.from(calendarInstant, location);

    for (final minute in minutes) {
      final candidate = resolve(
        location,
        year: calendarDate.year,
        month: calendarDate.month,
        day: calendarDate.day,
        hour: minute ~/ 60,
        minute: minute % 60,
      );
      if (candidate.millisecondsSinceEpoch >
          referenceInstant.millisecondsSinceEpoch) {
        return DateTime(
          candidate.year,
          candidate.month,
          candidate.day,
          candidate.hour,
          candidate.minute,
        );
      }
    }

    final tomorrow = DateTime.utc(
      calendarDate.year,
      calendarDate.month,
      calendarDate.day + 1,
    );
    final firstMinute = minutes.first;
    final nextDayCandidate = resolve(
      location,
      year: tomorrow.year,
      month: tomorrow.month,
      day: tomorrow.day,
      hour: firstMinute ~/ 60,
      minute: firstMinute % 60,
    );
    return DateTime(
      nextDayCandidate.year,
      nextDayCandidate.month,
      nextDayCandidate.day,
      nextDayCandidate.hour,
      nextDayCandidate.minute,
    );
  }

  static bool _matches(
    tz.TZDateTime value, {
    required int year,
    required int month,
    required int day,
    required int hour,
    required int minute,
    required int second,
    required int millisecond,
    required int microsecond,
  }) {
    return value.year == year &&
        value.month == month &&
        value.day == day &&
        value.hour == hour &&
        value.minute == minute &&
        value.second == second &&
        value.millisecond == millisecond &&
        value.microsecond == microsecond;
  }
}
