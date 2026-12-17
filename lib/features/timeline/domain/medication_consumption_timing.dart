/// Timing classification for an actual medication event against its explicit
/// planned dose time. A reminder notification time is deliberately not used.
enum MedicationConsumptionTiming {
  unknown,
  early,
  onTime,
  late,
}

MedicationConsumptionTiming classifyMedicationConsumptionTiming({
  required DateTime? scheduledAt,
  required DateTime actualTakenAt,
}) {
  if (scheduledAt == null) return MedicationConsumptionTiming.unknown;

  // A ten-minute deviation in either direction is an acceptable window.
  // Keep the boundary inclusive so exactly +/- 10 minutes remains green.
  final difference = actualTakenAt.difference(scheduledAt);
  final absoluteDifference =
      difference.isNegative ? -difference : difference;
  if (absoluteDifference <= const Duration(minutes: 10)) {
    return MedicationConsumptionTiming.onTime;
  }
  return difference.isNegative
      ? MedicationConsumptionTiming.early
      : MedicationConsumptionTiming.late;
}

/// Absolute elapsed difference between the planned and actual timestamps.
Duration medicationConsumptionTimingDifference({
  required DateTime scheduledAt,
  required DateTime actualTakenAt,
}) {
  final difference = actualTakenAt.difference(scheduledAt);
  return difference.isNegative ? -difference : difference;
}
