import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/domain/medication_consumption_timing.dart';

void main() {
  final scheduled = DateTime.utc(2026, 12, 12, 8);

  test('classifies any earlier instant as early, including a one-second deviation', () {
    expect(
      classifyMedicationConsumptionTiming(
        scheduledAt: scheduled,
        actualTakenAt: scheduled.subtract(const Duration(seconds: 1)),
      ),
      MedicationConsumptionTiming.early,
    );
  });

  test('classifies a ten-minute early deviation as early, not on time', () {
    expect(
      classifyMedicationConsumptionTiming(
        scheduledAt: scheduled,
        actualTakenAt: scheduled.subtract(const Duration(minutes: 10)),
      ),
      MedicationConsumptionTiming.early,
    );
  });

  test('classifies any later instant as late, including a one-second deviation', () {
    expect(
      classifyMedicationConsumptionTiming(
        scheduledAt: scheduled,
        actualTakenAt: scheduled.add(const Duration(seconds: 1)),
      ),
      MedicationConsumptionTiming.late,
    );
  });

  test('classifies a ten-minute late deviation as late, not on time', () {
    expect(
      classifyMedicationConsumptionTiming(
        scheduledAt: scheduled,
        actualTakenAt: scheduled.add(const Duration(minutes: 10)),
      ),
      MedicationConsumptionTiming.late,
    );
  });

  test('classifies an exact match as on time', () {
    expect(
      classifyMedicationConsumptionTiming(
        scheduledAt: scheduled,
        actualTakenAt: scheduled,
      ),
      MedicationConsumptionTiming.onTime,
    );
  });

  test('does not guess when the planned time is missing', () {
    expect(
      classifyMedicationConsumptionTiming(
        scheduledAt: null,
        actualTakenAt: scheduled,
      ),
      MedicationConsumptionTiming.unknown,
    );
  });

  test('compares instants across UTC and local representations', () {
    final localEquivalent = scheduled.toLocal();
    expect(
      classifyMedicationConsumptionTiming(
        scheduledAt: scheduled,
        actualTakenAt: localEquivalent,
      ),
      MedicationConsumptionTiming.onTime,
    );
  });

  test('returns an absolute difference for early and late doses', () {
    expect(
      medicationConsumptionTimingDifference(
        scheduledAt: scheduled,
        actualTakenAt: scheduled.subtract(const Duration(minutes: 12)),
      ),
      const Duration(minutes: 12),
    );
    expect(
      medicationConsumptionTimingDifference(
        scheduledAt: scheduled,
        actualTakenAt: scheduled.add(const Duration(minutes: 17)),
      ),
      const Duration(minutes: 17),
    );
  });
}
