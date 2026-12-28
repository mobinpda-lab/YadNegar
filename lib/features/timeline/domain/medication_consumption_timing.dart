import 'package:timezone/timezone.dart' as tz;
import 'package:yadnegar/core/time/event_wall_clock_resolver.dart';

/// Timing classification for an actual medication event against its explicit
/// planned dose time. A reminder notification time is deliberately not used.
///
/// The schedule picker has minute precision, so classification compares
/// minute buckets rather than raw timestamps. Recorded consumption timestamps
/// may contain seconds; those seconds must not turn an on-plan dose into an
/// early or late one.
enum MedicationConsumptionTiming {
  unknown,
  early,
  onTime,
  late,
}

int _minuteBucket(DateTime value) =>
    value.millisecondsSinceEpoch ~/ Duration.millisecondsPerMinute;

DateTime? _scheduledInstant(DateTime scheduledAt, String? timeZoneId) {
  if (scheduledAt.isUtc || timeZoneId == null) return scheduledAt.toUtc();
  try {
    final location = tz.getLocation(timeZoneId);
    return EventWallClockResolver.resolve(
      location,
      year: scheduledAt.year,
      month: scheduledAt.month,
      day: scheduledAt.day,
      hour: scheduledAt.hour,
      minute: scheduledAt.minute,
      second: scheduledAt.second,
      millisecond: scheduledAt.millisecond,
      microsecond: scheduledAt.microsecond,
    ).toUtc();
  } catch (_) {
    return null;
  }
}

MedicationConsumptionTiming classifyMedicationConsumptionTiming({
  required DateTime? scheduledAt,
  required DateTime actualTakenAt,
  String? timeZoneId,
}) {
  if (scheduledAt == null) return MedicationConsumptionTiming.unknown;
  final plannedInstant = _scheduledInstant(scheduledAt, timeZoneId);
  if (plannedInstant == null) return MedicationConsumptionTiming.unknown;

  final scheduledMinute = _minuteBucket(plannedInstant);
  final actualMinute = _minuteBucket(actualTakenAt.toUtc());
  if (actualMinute == scheduledMinute) {
    return MedicationConsumptionTiming.onTime;
  }
  return actualMinute < scheduledMinute
      ? MedicationConsumptionTiming.early
      : MedicationConsumptionTiming.late;
}

/// Absolute elapsed difference between the planned and actual instants.
/// This deliberately retains second/millisecond precision for reporting.
Duration? medicationConsumptionTimingDifference({
  required DateTime scheduledAt,
  required DateTime actualTakenAt,
  String? timeZoneId,
}) {
  final plannedInstant = _scheduledInstant(scheduledAt, timeZoneId);
  if (plannedInstant == null) return null;
  final difference = actualTakenAt.toUtc().difference(plannedInstant);
  return difference.isNegative ? -difference : difference;
}
