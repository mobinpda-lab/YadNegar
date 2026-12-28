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
