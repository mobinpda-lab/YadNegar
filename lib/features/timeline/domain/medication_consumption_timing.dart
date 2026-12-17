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

  // The product contract defines no grace period. Only the exact planned
  // instant is on time; every earlier or later instant is a deviation.
  final difference = actualTakenAt.difference(scheduledAt);
  if (difference == Duration.zero) return MedicationConsumptionTiming.onTime;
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
