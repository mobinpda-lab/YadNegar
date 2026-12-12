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
  if (actualTakenAt.isBefore(scheduledAt)) {
    return MedicationConsumptionTiming.early;
  }
  if (actualTakenAt.isAfter(scheduledAt)) {
    return MedicationConsumptionTiming.late;
  }
  return MedicationConsumptionTiming.onTime;
}

/// Absolute elapsed difference between the planned and actual timestamps.
Duration medicationConsumptionTimingDifference({
  required DateTime scheduledAt,
  required DateTime actualTakenAt,
}) {
  final difference = actualTakenAt.difference(scheduledAt);
  return difference.isNegative ? -difference : difference;
}
