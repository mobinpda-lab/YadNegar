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

MedicationConsumptionTiming classifyMedicationConsumptionTiming({
  required DateTime? scheduledAt,
  required DateTime actualTakenAt,
}) {
  if (scheduledAt == null) return MedicationConsumptionTiming.unknown;

  final scheduledMinute = _minuteBucket(scheduledAt);
  final actualMinute = _minuteBucket(actualTakenAt);
  if (actualMinute == scheduledMinute) {
    return MedicationConsumptionTiming.onTime;
  }
  return actualMinute < scheduledMinute
      ? MedicationConsumptionTiming.early
      : MedicationConsumptionTiming.late;
}

/// Absolute elapsed difference between the planned and actual timestamps.
/// This deliberately retains second/millisecond precision for reporting.
Duration medicationConsumptionTimingDifference({
  required DateTime scheduledAt,
  required DateTime actualTakenAt,
}) {
  final difference = actualTakenAt.difference(scheduledAt);
  return difference.isNegative ? -difference : difference;
}
